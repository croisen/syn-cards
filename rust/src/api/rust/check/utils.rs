use crate::api::diagnostics::Diagnostics;
use crate::core::parser::pratt::Token2;
use crate::langs::rust::ast::RustAst;
use crate::langs::rust::ast::expression::RustExpression;
use crate::langs::rust::ast::item::RustItem;
use crate::langs::rust::ast::item::function::RustFunction;
use crate::langs::rust::ast::statement::RustStatement;

#[flutter_rust_bridge::frb(ignore)]
pub fn ast(source: &str) -> (Vec<RustAst>, Diagnostics) {
    let output = RustAst::new(source);
    (output.root, Diagnostics::new(output.errors))
}

#[flutter_rust_bridge::frb(ignore)]
pub fn find_function<'a>(
    items: &'a [RustAst],
    name: &str,
) -> Option<&'a RustFunction> {
    items.iter().find_map(|node| match &node.item {
        RustItem::Function(function) if function.name.text == name => {
            Some(function)
        }
        _ => None,
    })
}

#[flutter_rust_bridge::frb(ignore)]
pub fn find_non_main_function(items: &[RustAst]) -> Option<&RustFunction> {
    items.iter().find_map(|node| match &node.item {
        RustItem::Function(function) if function.name.text != "main" => {
            Some(function)
        }
        _ => None,
    })
}

#[flutter_rust_bridge::frb(ignore)]
pub fn main_statements(items: &[RustAst]) -> Option<&[RustStatement]> {
    find_function(items, "main")
        .map(|function| function.body.statements.as_slice())
}

#[flutter_rust_bridge::frb(ignore)]
pub fn expression_statement(
    statement: &RustStatement,
) -> Option<&RustExpression> {
    match statement {
        RustStatement::Expression { expression, .. } => Some(expression),
        _ => None,
    }
}

#[flutter_rust_bridge::frb(ignore)]
pub fn check_expression_print(
    diagnostics: &mut Diagnostics,
    expected: &RustExpression,
    actual: &RustExpression,
) -> bool {
    if let RustExpression::Block(blocks) = expected {
        if let Some(expression) = blocks
            .first()
            .and_then(|block| block.statements.first())
            .and_then(expression_statement)
        {
            return check_expression_print(diagnostics, expression, actual);
        }
    }
    if let RustExpression::Block(blocks) = actual {
        if let Some(expression) = blocks
            .first()
            .and_then(|block| block.statements.first())
            .and_then(expression_statement)
        {
            return check_expression_print(diagnostics, expected, expression);
        }
    }
    // AST print calls carry their argument as an expression; compare the values
    // directly while requiring both sides to be print/println calls.
    match (expected, actual) {
        (
            RustExpression::FunctionCall { callee: ec, args: ea },
            RustExpression::FunctionCall { callee: ac, args: aa },
        ) if is_print_callee(ec) && is_print_callee(ac) => {
            if let (
                RustExpression::Identifier(expected_name),
                RustExpression::Identifier(actual_name),
            ) = (ec.as_ref(), ac.as_ref())
            {
                if expected_name.text != actual_name.text {
                    diagnostics.record_good(
                        "The print call is close enough to the drill",
                        Some(actual_name.line),
                        Some(actual_name.col),
                    );
                }
            }
            let ev = ea.last();
            let av = aa.last();
            match (ev, av) {
                (Some(e), Some(a)) => compare_expr(diagnostics, e, a),
                _ => false,
            }
        }
        _ => {
            let (line, col) =
                expression_location(actual).unwrap_or((None, None));
            diagnostics.record_again(
                "Expected a `print!` or `println!` call",
                line,
                col,
            );
            false
        }
    }
}

fn is_print_callee(expr: &RustExpression) -> bool {
    matches!(expr, RustExpression::Identifier(name) if matches!(name.text.as_str(), "print" | "println"))
}

#[flutter_rust_bridge::frb(ignore)]
pub fn mark(conditions: &mut [(bool, String)], index: usize, result: bool) {
    if let Some((passed, _)) = conditions.get_mut(index) {
        *passed = result;
    }
}

#[flutter_rust_bridge::frb(ignore)]
pub fn check_let(
    diagnostics: &mut Diagnostics,
    expected: &RustStatement,
    actual: &RustStatement,
) -> bool {
    let RustStatement::Let {
        mutable: expected_mut,
        name: expected_name,
        r#type: expected_type,
        init: expected_init,
    } = expected
    else {
        return false;
    };
    let RustStatement::Let { mutable, name, r#type, init } = actual else {
        diagnostics.record_again("Expecting a let declaration", None, None);
        return false;
    };
    let (line, col) = (Some(name.line), Some(name.col));
    let mut ok = true;
    if close_enough(&expected_name.text, &name.text) {
        if name.text != expected_name.text {
            diagnostics.record_good(
                "The variable name is close enough to the drill",
                line,
                col,
            );
        }
    } else {
        diagnostics.record_hard(
            format!(
                "Expected variable `{}` but found `{}`",
                expected_name.text, name.text
            ),
            line,
            col,
        );
        ok = false;
    }
    if mutable != expected_mut {
        diagnostics.record_hard(
            "The variable mutability does not match the drill",
            line,
            col,
        );
        ok = false;
    }
    if !rust_type_matches(expected_type.as_ref(), r#type.as_ref()) {
        diagnostics.record_hard(
            "The variable type does not match the drill",
            line,
            col,
        );
        ok = false;
    }
    match (expected_init, init) {
        (Some(a), Some(b)) => ok &= compare_expr(diagnostics, a, b),
        (Some(_), None) => {
            diagnostics.record_hard(
                "Expected an initializer for the variable",
                line,
                col,
            );
            ok = false;
        }
        (None, Some(_)) => diagnostics.record_good(
            "The variable has an extra initializer",
            line,
            col,
        ),
        (None, None) => (),
    }
    ok
}

pub(super) fn rust_type_matches(
    expected: Option<&crate::langs::rust::ast::r#type::RustType>,
    actual: Option<&crate::langs::rust::ast::r#type::RustType>,
) -> bool {
    use crate::langs::rust::ast::r#type::RustType as T;
    match (expected, actual) {
        (None, None) => true,
        (Some(T::Path(a)), Some(T::Path(b))) => {
            a.len() == b.len() && a.iter().zip(b).all(|(a, b)| a.text == b.text)
        }
        (Some(T::Reference(al, am, at)), Some(T::Reference(bl, bm, bt))) => {
            am == bm
                && al.as_ref().map(|l| l.0.text.as_str())
                    == bl.as_ref().map(|l| l.0.text.as_str())
                && rust_type_matches(Some(at), Some(bt))
        }
        (Some(T::Tuple(a)), Some(T::Tuple(b))) => {
            a.len() == b.len()
                && a.iter()
                    .zip(b)
                    .all(|(a, b)| rust_type_matches(Some(a), Some(b)))
        }
        (Some(T::Slice(a)), Some(T::Slice(b))) => {
            rust_type_matches(Some(a), Some(b))
        }
        (Some(T::Array(at, ae)), Some(T::Array(bt, be))) => {
            rust_type_matches(Some(at), Some(bt)) && expression_matches(ae, be)
        }
        (Some(T::Fn(aa, ar)), Some(T::Fn(ba, br))) => {
            aa.len() == ba.len()
                && aa
                    .iter()
                    .zip(ba)
                    .all(|(a, b)| rust_type_matches(Some(a), Some(b)))
                && rust_type_matches(ar.as_deref(), br.as_deref())
        }
        (Some(T::Inferred), Some(T::Inferred)) => true,
        _ => format!("{expected:?}") == format!("{actual:?}"),
    }
}

pub(super) fn rust_type_location(
    r#type: &crate::langs::rust::ast::r#type::RustType,
) -> (Option<usize>, Option<usize>) {
    use crate::langs::rust::ast::r#type::RustType as T;
    let token = match r#type {
        T::Path(path) => path.first(),
        T::Reference(_, _, inner) | T::Slice(inner) => {
            return rust_type_location(inner);
        }
        T::Tuple(items) => {
            return items
                .first()
                .map(rust_type_location)
                .unwrap_or((None, None));
        }
        T::Array(inner, _) => return rust_type_location(inner),
        T::Fn(args, ret) => {
            return args
                .first()
                .map(rust_type_location)
                .or_else(|| ret.as_deref().map(rust_type_location))
                .unwrap_or((None, None));
        }
        T::Inferred => None,
    };
    token
        .map(|token| (Some(token.line), Some(token.col)))
        .unwrap_or((None, None))
}

#[flutter_rust_bridge::frb(ignore)]
pub fn check_print(
    diagnostics: &mut Diagnostics,
    expected: &RustStatement,
    actual: &RustStatement,
) -> bool {
    let (Some(a), Some(b)) = (print_value(expected), print_value(actual))
    else {
        let location = statement_location(actual);
        let (line, col) = location.unwrap_or((None, None));
        diagnostics.record_again(
            "Expected a `print!` or `println!` call",
            line,
            col,
        );
        return false;
    };
    compare_expr(diagnostics, a, b)
}

fn print_value(statement: &RustStatement) -> Option<&RustExpression> {
    let RustStatement::Expression {
        expression: RustExpression::FunctionCall { callee, args },
        ..
    } = statement
    else {
        return None;
    };
    let RustExpression::Identifier(name) = callee.as_ref() else { return None };
    if !is_print_name(&name.text) {
        return None;
    }
    match args.as_slice() {
        [value] => Some(value),
        [RustExpression::Literal(format), value, ..]
            if format.text.contains("{}") =>
        {
            Some(value)
        }
        _ => None,
    }
}

#[flutter_rust_bridge::frb(ignore)]
pub fn compare_expr(
    diagnostics: &mut Diagnostics,
    expected: &RustExpression,
    actual: &RustExpression,
) -> bool {
    if expression_matches(expected, actual) {
        if !expression_matches_exact(expected, actual) {
            let (line, col) =
                expression_location(actual).unwrap_or((None, None));
            diagnostics.record_good(
                "The expression is close enough to the drill",
                line,
                col,
            );
        }
        return true;
    }
    let (line, col) = expression_location(actual).unwrap_or((None, None));
    diagnostics.record_hard(
        "The expression does not match the drill",
        line,
        col,
    );
    false
}

pub(super) fn statement_location(
    statement: &RustStatement,
) -> Option<(Option<usize>, Option<usize>)> {
    match statement {
        RustStatement::Let { init: Some(expression), .. }
        | RustStatement::Expression { expression, .. }
        | RustStatement::Return(Some(expression)) => {
            expression_location(expression)
        }
        _ => None,
    }
}

fn expression_location(
    expression: &RustExpression,
) -> Option<(Option<usize>, Option<usize>)> {
    use RustExpression as E;
    let token: &Token2 = match expression {
        E::Identifier(token) | E::Literal(token) => token,
        E::Path(tokens) => tokens.first()?,
        E::UnaryOp { op, .. }
        | E::UnaryMutable { op, .. }
        | E::BinaryOp { op, .. } => op,
        E::FieldAccess { field, .. } => field,
        E::FunctionCall { callee, .. } => return expression_location(callee),
        E::Index { receiver, .. } => return expression_location(receiver),
        E::Parenthesized(inner) => return expression_location(inner),
        E::Block(_)
        | E::If { .. }
        | E::While { .. }
        | E::For { .. }
        | E::Loop(_)
        | E::Match(_, _)
        | E::Tuple(_)
        | E::Array(_)
        | E::Struct(_, _) => return None,
    };
    Some((Some(token.line), Some(token.col)))
}

fn expression_matches(a: &RustExpression, b: &RustExpression) -> bool {
    expression_matches_mode(a, b, true)
}

fn expression_matches_exact(a: &RustExpression, b: &RustExpression) -> bool {
    expression_matches_mode(a, b, false)
}

fn expression_matches_mode(
    a: &RustExpression,
    b: &RustExpression,
    allow_close: bool,
) -> bool {
    use RustExpression as E;
    match (a, b) {
        (E::Identifier(a), E::Identifier(b)) => {
            if allow_close {
                close_enough(&a.text, &b.text)
            } else {
                a.text == b.text
            }
        }
        (E::Literal(a), E::Literal(b)) => a.text == b.text,
        (E::Path(a), E::Path(b)) => {
            a.iter().map(|x| &x.text).eq(b.iter().map(|x| &x.text))
        }
        (E::UnaryOp { op: ao, expr: ae }, E::UnaryOp { op: bo, expr: be }) => {
            ao.text == bo.text && expression_matches_mode(ae, be, allow_close)
        }
        (
            E::BinaryOp { op: ao, left: al, right: ar },
            E::BinaryOp { op: bo, left: bl, right: br },
        ) => {
            ao.text == bo.text
                && ((expression_matches_mode(al, bl, allow_close)
                    && expression_matches_mode(ar, br, allow_close))
                    || (matches!(
                        ao.text.as_str(),
                        "+" | "*" | "==" | "!=" | "&&" | "||"
                    ) && expression_matches_mode(al, br, allow_close)
                        && expression_matches_mode(ar, bl, allow_close)))
        }
        (
            E::FunctionCall { callee: ac, args: aa },
            E::FunctionCall { callee: bc, args: ba },
        ) => {
            expression_matches_mode(ac, bc, allow_close)
                && aa.len() == ba.len()
                && aa
                    .iter()
                    .zip(ba)
                    .all(|(a, b)| expression_matches_mode(a, b, allow_close))
        }
        (
            E::FieldAccess { receiver: ar, field: af },
            E::FieldAccess { receiver: br, field: bf },
        ) => af.text == bf.text && expression_matches_mode(ar, br, allow_close),
        (
            E::Index { receiver: ar, index: ai },
            E::Index { receiver: br, index: bi },
        ) => {
            expression_matches_mode(ar, br, allow_close)
                && expression_matches_mode(ai, bi, allow_close)
        }
        (E::Parenthesized(a), b) => expression_matches_mode(a, b, allow_close),
        (a, E::Parenthesized(b)) => expression_matches_mode(a, b, allow_close),
        (E::Tuple(a), E::Tuple(b)) | (E::Array(a), E::Array(b)) => {
            a.len() == b.len()
                && a.iter()
                    .zip(b)
                    .all(|(a, b)| expression_matches_mode(a, b, allow_close))
        }
        _ => false,
    }
}

/// Identifier matching allows small typing mistakes while keeping operators,
/// literals, and Rust syntax exact.
pub(super) fn close_enough(expected: &str, actual: &str) -> bool {
    if expected == actual {
        return true;
    }
    let a: Vec<char> = expected.chars().collect();
    let b: Vec<char> = actual.chars().collect();
    if a.len().abs_diff(b.len()) > 1 {
        return false;
    }
    let mut prev: Vec<usize> = (0..=b.len()).collect();
    let mut cur = vec![0; b.len() + 1];
    for (i, ac) in a.iter().enumerate() {
        cur[0] = i + 1;
        for (j, bc) in b.iter().enumerate() {
            cur[j + 1] = (prev[j + 1] + 1)
                .min(cur[j] + 1)
                .min(prev[j] + usize::from(ac != bc));
        }
        std::mem::swap(&mut prev, &mut cur);
    }
    let distance = prev[b.len()];
    distance <= 1 || (a.len().min(b.len()) >= 5 && distance <= 2)
}

fn is_print_name(name: &str) -> bool {
    matches!(name, "print" | "println")
}
