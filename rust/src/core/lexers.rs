use std::collections::HashMap;
use std::fmt::Debug;

use logos::{Lexer, Logos};

use crate::core::errors::SyncardsError;
use crate::core::errors::kind::SyncardsErrorKind;

#[derive(Default, Debug, Clone, Copy, PartialEq, Eq)]
pub struct LexerExtras {
    pub line: usize,
    pub col: usize,
}

#[derive(Default, Debug, Clone, PartialEq)]
pub struct Token<'a, TK>
where
    TK: Logos<'a, Source = str, Error = SyncardsErrorKind, Extras = LexerExtras>
        + Default
        + Clone
        + PartialEq
        + Debug,
{
    pub kind: TK,
    pub text: &'a str,
    pub line: usize,
    pub col: usize,
}

impl<'a, TK> Token<'a, TK>
where
    TK: Logos<'a, Source = str, Error = SyncardsErrorKind, Extras = LexerExtras>
        + Default
        + Clone
        + PartialEq
        + Debug,
{
    pub fn new(kind: TK, text: &'a str, extras: LexerExtras) -> Self {
        Self { kind, text, line: extras.line, col: extras.col }
    }

    pub fn tokenize(source: &'a str) -> (Vec<Self>, Vec<SyncardsError>) {
        let mut lexer = TK::lexer(source);
        lexer.extras = LexerExtras { line: 1, col: 0 };
        let mut tokens = vec![];
        let mut errors = vec![];
        let mut pairs = vec![];

        let p = HashMap::from([
            ("(", ")"),
            ("[", "]"),
            ("{", "}"),
            (")", "("),
            ("]", "["),
            ("}", "{"),
        ]);

        while let Some(t) = lexer.next() {
            let span = lexer.span();
            let span = (span.start, span.end);
            let text = lexer.slice();

            let mut extras = lexer.extras;
            extras.col = span.0 - extras.col + 1;
            match t {
                Ok(kind) => {
                    if matches!(text, "\n" | "\r\n") {
                        lexer.extras.line += 1;
                        lexer.extras.col = span.1;
                        continue;
                    }

                    let t = Self::new(kind, text, extras);
                    tokens.push(t.clone());
                    match text {
                        "{" | "(" | "[" => pairs.push(t),
                        "}" | ")" | "]" => {
                            pairs.pop_if(|t| t.text == p[text]).or_else(|| {
                                pairs.push(t);
                                None
                            });
                        }
                        _ => {}
                    };
                }
                Err(kind) => errors.push(SyncardsError::new(
                    kind,
                    extras.line,
                    extras.col,
                )),
            }
        }

        for token in pairs {
            let (text, line, col) = (token.text, token.line, token.col);
            errors.push(SyncardsError::unmatched_token_pair(text, line, col));
        }

        (tokens, errors)
    }
}

pub fn reserved_keyword<'a, T>(
    lex: &mut Lexer<'a, T>,
) -> Result<(), SyncardsErrorKind>
where
    T: Logos<'a, Source = str, Error = SyncardsErrorKind, Extras = LexerExtras>,
{
    let text = lex.slice();
    Err(SyncardsErrorKind::ReservedKeyword(format!(
        "{text} is a reserved keyword that is not used in the language yet",
    )))
}
