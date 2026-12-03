use crate::api::diagnostics::Diagnostics;
use crate::api::rust::check::utils::{
    ast, check_expression_print, check_let, close_enough, compare_expr,
    expression_statement, find_function, mark,
};
use crate::langs::rust::ast::expression::RustExpression;
use crate::langs::rust::ast::pattern::RustPattern;
fn pattern_matches(a: &RustPattern, b: &RustPattern) -> bool {
    pattern_matches_mode(a, b, true)
}

fn pattern_matches_exact(a: &RustPattern, b: &RustPattern) -> bool {
    pattern_matches_mode(a, b, false)
}

fn pattern_matches_mode(
    a: &RustPattern,
    b: &RustPattern,
    allow_close: bool,
) -> bool {
    match (a, b) {
        (RustPattern::Wildcard, RustPattern::Wildcard) => true,
        (RustPattern::Identifier(a), RustPattern::Identifier(b)) => {
            if allow_close {
                close_enough(&a.text, &b.text)
            } else {
                a.text == b.text
            }
        }
        (RustPattern::Literal(a), RustPattern::Literal(b)) => a.text == b.text,
        (RustPattern::Tuple(a), RustPattern::Tuple(b)) => {
            a.len() == b.len()
                && a.iter()
                    .zip(b)
                    .all(|(a, b)| pattern_matches_mode(a, b, allow_close))
        }
        _ => false,
    }
}
#[flutter_rust_bridge::frb(ignore)]
pub fn check_match_statement(
    d: &mut Diagnostics,
    c: &mut [(bool, String)],
    generated: &str,
    user: &str,
) {
    let (g, ge) = ast(generated);
    let (u, ue) = ast(user);
    if !ue.is_empty() {
        d.d.extend(ue.d);
        return;
    }
    if !ge.is_empty() {
        d.record_again(
            "The generated drill answer could not be parsed",
            None,
            None,
        );
        return;
    }
    let (Some(g), Some(u)) =
        (find_function(&g, "main"), find_function(&u, "main"))
    else {
        d.record_again("Could not find the `main` function", None, None);
        return;
    };
    let (gs, us) = (&g.body.statements, &u.body.statements);
    let (Some(gdecl), Some(udecl)) = (gs.first(), us.first()) else {
        d.record_again(
            "Missing the variable declaration before the match",
            None,
            None,
        );
        return;
    };
    mark(c, 0, check_let(d, gdecl, udecl));
    let (
        Some(RustExpression::Match(gv, ga)),
        Some(RustExpression::Match(uv, ua)),
    ) = (
        gs.get(1).and_then(expression_statement),
        us.get(1).and_then(expression_statement),
    )
    else {
        d.record_again("Expecting a match statement", None, None);
        return;
    };
    mark(c, 1, compare_expr(d, gv, uv));
    if ga.len() != ua.len() {
        d.record_hard(
            format!("Expected {} match arms but found {}", ga.len(), ua.len()),
            None,
            None,
        )
    }
    for (i, e) in ga.iter().enumerate() {
        let ci = 2 + i * 2;
        let Some(a) = ua.get(i) else {
            mark(c, ci, false);
            mark(c, ci + 1, false);
            d.record_hard(format!("Missing match arm {}", i + 1), None, None);
            continue;
        };
        let p = pattern_matches(&e.pattern, &a.pattern);
        if p && !pattern_matches_exact(&e.pattern, &a.pattern) {
            d.record_good(
                "The match pattern is close enough to the drill",
                None,
                None,
            );
        }
        if !p {
            d.record_hard(
                "The match pattern does not match the drill",
                None,
                None,
            )
        }
        mark(c, ci, p);
        let print = check_expression_print(d, &e.body, &a.body);
        mark(c, ci + 1, print)
    }
}
