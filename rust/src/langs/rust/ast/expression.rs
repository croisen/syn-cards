use crate::core::edit::{close_enough, edit_distance_sen};
use crate::core::parser::pratt::{
    PrattAssociativity, PrattLanguage, Token2, parse_expr,
};
use crate::langs::rust::ast::pattern::RustPattern;
use crate::langs::rust::ast::statement::RustStatement;
use crate::langs::rust::ast::{RustAst, RustParserState, parse_block};
use crate::langs::rust::lexer::{RustToken, RustTokenKind};

#[derive(Debug, Clone)]
pub enum RustExpression {
    Identifier(Token2),
    Literal(Token2),
    Path(Vec<Token2>),
    UnaryMutable {
        op: Token2,
        r#mut: bool,
        expr: Box<RustExpression>,
    },
    UnaryOp {
        op: Token2,
        expr: Box<RustExpression>,
    },
    BinaryOp {
        op: Token2,
        left: Box<RustExpression>,
        right: Box<RustExpression>,
    },
    FunctionCall {
        callee: Box<RustExpression>,
        args: Vec<RustExpression>,
    },
    FieldAccess {
        receiver: Box<RustExpression>,
        field: Token2,
    },
    Index {
        receiver: Box<RustExpression>,
        index: Box<RustExpression>,
    },
    Parenthesized(Box<RustExpression>), // we don't use this but rust differentiates it
    Block(Vec<RustBlock>),
    If {
        cond: Box<RustExpression>,
        r#then: RustBlock,
        r#else: Option<RustBlock>,
    },
    While {
        cond: Box<RustExpression>,
        body: RustBlock,
    },
    For {
        var: Token2,
        iter: Box<RustExpression>,
        body: RustBlock,
    },
    Loop(RustBlock),
    Match(Box<RustExpression>, Vec<RustMatchArm>),
    Tuple(Vec<RustExpression>),
    Array(Vec<RustExpression>),
    Struct(Vec<Token2>, Vec<RustFieldInit>),
}

impl RustExpression {
    pub fn new<'a>(state: &mut RustParserState<'a>) -> Self {
        parse_expr::<Self>(state, 0)
            .unwrap_or(Self::Identifier(Token2::default()))
    }
}

impl<'a> PrattLanguage<'a> for RustExpression {
    type Root = RustAst;
    type TokenKind = RustTokenKind;

    fn parse_atom(state: &mut RustParserState<'a>) -> Option<Self> {
        if take_close_keyword(state, "if") {
            let cond = parse_expr::<Self>(state, 0)?;
            let r#then = take_block(state)?;
            let r#else = if take_close_keyword(state, "else") {
                if eat_close_keyword(state, "if") {
                    let nested = Self::parse_atom(state)?;
                    Some(RustBlock {
                        statements: vec![RustStatement::Expression {
                            expression: nested,
                            has_semicolon: false,
                        }],
                        level: 0,
                    })
                } else {
                    Some(take_block(state)?)
                }
            } else {
                None
            };
            return Some(Self::If { cond: cond.into(), r#then, r#else });
        }
        if take_close_keyword(state, "while") {
            let cond = parse_expr::<Self>(state, 0)?;
            return Some(Self::While {
                cond: cond.into(),
                body: take_block(state)?,
            });
        }
        if take_close_keyword(state, "for") {
            let var = state.token_current()?.into();
            state.advance();
            if !state.token_take_text_sen("in") {
                return None;
            }
            let iter = parse_expr::<Self>(state, 0)?;
            return Some(Self::For {
                var,
                iter: iter.into(),
                body: take_block(state)?,
            });
        }
        if take_close_keyword(state, "loop") {
            return Some(Self::Loop(take_block(state)?));
        }
        if take_close_keyword(state, "match") {
            let value = parse_expr::<Self>(state, 0)?;
            if !state.token_take_text_sen("{") {
                return None;
            }
            let mut arms = Vec::new();
            while state.not_at_end() && !state.token_eat_text_sen("}") {
                let pattern = parse_pattern(state)?;
                let guard = if take_close_keyword(state, "if") {
                    Some(parse_expr::<Self>(state, 0)?)
                } else {
                    None
                };
                if !state.token_take_text_sen("=>") {
                    return None;
                }
                let body = parse_expr::<Self>(state, 0)?;
                arms.push(RustMatchArm { pattern, guard, body });
                if !state.token_take_text_sen(",")
                    && !state.token_eat_text_sen("}")
                {
                    return None;
                }
            }
            state.token_take_text_sen("}");
            return Some(Self::Match(value.into(), arms));
        }
        if state.token_eat_text_sen("{") {
            return Some(Self::Block(vec![take_block(state)?]));
        }
        if state.token_eat_text_sen("(") {
            state.advance();
            let Some(expr) = parse_expr::<Self>(state, 0) else {
                state.record_syntax_error("Error in parsing atom expression");
                return None;
            };

            // it's a tuple now
            if state.token_eat_text_sen(",") {
                let mut values = vec![expr];
                state.advance();

                loop {
                    if state.token_eat_text_sen(")") {
                        state.advance();
                        break;
                    }

                    let Some(expr2) = parse_expr::<Self>(state, 0) else {
                        state.record_syntax_error(
                            "Failed to parse expr for tuple",
                        );
                        return None;
                    };

                    values.push(expr2);
                    if state.token_eat_text_sen(",") {
                        state.advance();
                    }
                }

                return Some(Self::Tuple(values));
            }

            state.token_expect_text_sen(")");
            state.token_take_text_sen(")");
            return Some(Self::Parenthesized(expr.into()));
        }

        if state.token_eat_kinds(&[
            RustTokenKind::String,
            RustTokenKind::Integer,
            RustTokenKind::Float,
        ]) {
            return Some(Self::Literal(state.token_current().unwrap().into()));
        }

        // identifiers and path expressions
        if state
            .token_eat_kinds(&[RustTokenKind::Identifier, RustTokenKind::Macro])
        {
            let token2 = Token2::from(state.token_current().unwrap());
            if state.token_peek_at_text(1) == Some("::") {
                state.seek_offset(2);
                let mut path = vec![token2];
                while state.not_at_end() {
                    if state.token_eat_kind(RustTokenKind::Identifier) {
                        path.push(state.token_current().unwrap().into());
                        state.advance();
                    }

                    if !state.token_eat_text_sen("::") {
                        break;
                    }

                    state.advance();
                }

                return Some(Self::Path(path));
            }

            return Some(Self::Identifier(token2));
        }

        state.record_unexpected_token();
        None
    }

    fn parse_prefix(
        state: &mut RustParserState<'a>,
        min_bp: isize,
        op: Token2,
    ) -> Option<Self> {
        Some(Self::UnaryOp {
            op,
            expr: parse_expr::<Self>(state, min_bp)?.into(),
        })
    }

    fn parse_infix(
        state: &mut RustParserState<'a>,
        min_bp: isize,
        op: Token2,
        lhs: Self,
    ) -> Option<Self> {
        Some(Self::BinaryOp {
            op,
            left: lhs.into(),
            right: parse_expr::<Self>(state, min_bp)?.into(),
        })
    }

    fn parse_postfix(
        state: &mut RustParserState<'a>,
        op: Token2,
        lhs: Self,
    ) -> Option<Self> {
        match op.text.as_str() {
            "(" => {
                let mut args = Vec::new();
                while state.not_at_end() && !state.token_eat_text_sen(")") {
                    args.push(parse_expr::<Self>(state, 0)?);
                    if !state.token_eat_text_sen(",") {
                        break;
                    }
                    state.advance();
                }
                state.token_expect_text_sen(")");
                if state.token_eat_text_sen(")") {
                    state.advance();
                }
                let callee = normalize_macro(lhs);
                Some(Self::FunctionCall { callee: callee.into(), args })
            }
            "[" => {
                if matches!(&lhs, Self::Identifier(id) if id.text.ends_with('!'))
                {
                    let mut args = Vec::new();
                    while state.not_at_end() && !state.token_eat_text_sen("]") {
                        args.push(parse_expr::<Self>(state, 0)?);
                        if !state.token_eat_text_sen(",") {
                            break;
                        }
                        state.advance();
                    }
                    state.token_expect_text_sen("]");
                    if state.token_eat_text_sen("]") {
                        state.advance();
                    }
                    Some(Self::FunctionCall {
                        callee: normalize_macro(lhs).into(),
                        args,
                    })
                } else {
                    let index = parse_expr::<Self>(state, 0)?;
                    state.token_expect_text_sen("]");
                    if state.token_eat_text_sen("]") {
                        state.advance();
                    }
                    Some(Self::Index {
                        receiver: lhs.into(),
                        index: index.into(),
                    })
                }
            }
            "." => Some(Self::FieldAccess {
                receiver: lhs.into(),
                field: {
                    let field = state.token_current()?.into();
                    state.advance();
                    field
                },
            }),
            _ => None,
        }
    }

    fn prefix_binding(token: &RustToken<'a>) -> Option<PrattAssociativity> {
        match token.text {
            "-" | "!" | "*" | "&" => Some(PrattAssociativity::Right(12)),
            _ => None,
        }
    }

    fn infix_binding(token: &RustToken<'a>) -> Option<PrattAssociativity> {
        match token.text {
            // Multiply
            "*" | "/" | "%" => Some(PrattAssociativity::Left(11)),

            // Add
            "+" | "-" => Some(PrattAssociativity::Left(10)),

            // Bitwise
            "<<" | ">>" => Some(PrattAssociativity::Left(9)),
            "&" => Some(PrattAssociativity::Left(8)),
            "^" => Some(PrattAssociativity::Left(7)),
            "|" => Some(PrattAssociativity::Left(6)),

            // Logical
            "&&" => Some(PrattAssociativity::Left(5)),
            "||" => Some(PrattAssociativity::Left(4)),

            // Comp
            "<" | ">" | "<=" | ">=" => Some(PrattAssociativity::None(3)),
            ".." | "..=" => Some(PrattAssociativity::Left(3)),

            // Equal
            "==" | "!=" => Some(PrattAssociativity::None(2)),

            // Assignment
            "=" => Some(PrattAssociativity::Right(1)),
            "+=" => Some(PrattAssociativity::Right(1)),
            "-=" => Some(PrattAssociativity::Right(1)),
            "*=" => Some(PrattAssociativity::Right(1)),
            "%=" => Some(PrattAssociativity::Right(1)),
            "/=" => Some(PrattAssociativity::Right(1)),
            "&=" => Some(PrattAssociativity::Right(1)),
            "|=" => Some(PrattAssociativity::Right(1)),
            "^=" => Some(PrattAssociativity::Right(1)),
            "<<=" => Some(PrattAssociativity::Right(1)),
            "=>>" => Some(PrattAssociativity::Right(1)),
            _ => None,
        }
    }

    fn postfix_binding(token: &RustToken<'a>) -> Option<PrattAssociativity> {
        match token.text {
            "." | "(" | "[" => Some(PrattAssociativity::Left(14)),
            "as" => Some(PrattAssociativity::Left(13)),
            _ => None,
        }
    }
}

fn take_block(state: &mut RustParserState<'_>) -> Option<RustBlock> {
    if !state.token_take_text_sen("{") {
        return None;
    }
    Some(parse_block(state))
}

fn eat_close_keyword(state: &mut RustParserState<'_>, keyword: &str) -> bool {
    let Some(actual) = state.token_current().map(|token| token.text) else {
        return false;
    };
    let distance = edit_distance_sen(keyword, actual);
    close_enough(keyword, distance)
}

fn take_close_keyword(state: &mut RustParserState<'_>, keyword: &str) -> bool {
    if !eat_close_keyword(state, keyword) {
        return false;
    }
    if let Some(actual) = state.token_current().map(|token| token.text) {
        if edit_distance_sen(keyword, actual) != 0 {
            state.record_close_enough(keyword);
        }
    }
    state.advance();
    true
}

fn parse_pattern(state: &mut RustParserState<'_>) -> Option<RustPattern> {
    let token = state.token_current()?;
    let pattern = match token.text {
        "_" => RustPattern::Wildcard,
        "(" => {
            state.advance();
            let mut values = Vec::new();
            while state.not_at_end() && !state.token_eat_text_sen(")") {
                values.push(parse_pattern(state)?);
                if state.token_take_text_sen(",") {
                    state.advance();
                } else {
                    break;
                }
            }
            state.token_take_text_sen(")");
            RustPattern::Tuple(values)
        }
        _ if matches!(
            token.kind,
            RustTokenKind::Integer
                | RustTokenKind::Float
                | RustTokenKind::String
        ) =>
        {
            RustPattern::Literal(token.into())
        }
        _ => RustPattern::Identifier(token.into()),
    };
    if !matches!(state.token_current().map(|t| t.text), Some("(")) {
        state.advance();
    }
    Some(pattern)
}

fn normalize_macro(expr: RustExpression) -> RustExpression {
    match expr {
        RustExpression::Identifier(mut token) if token.text.ends_with('!') => {
            token.text.pop();
            RustExpression::Identifier(token)
        }
        other => other,
    }
}

#[derive(Debug, Clone)]
pub struct RustBlock {
    pub statements: Vec<RustStatement>,
    pub level: usize,
}

#[derive(Debug, Clone)]
pub struct RustMatchArm {
    pub pattern: RustPattern,
    pub guard: Option<RustExpression>,
    pub body: RustExpression,
}

#[derive(Debug, Clone)]
pub struct RustFieldInit {
    pub name: Token2,
    pub expr: RustExpression,
}
