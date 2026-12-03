use crate::api::diagnostics::Diagnostics;
use crate::api::rust::check::utils::{
    ast, check_expression_print, compare_expr, expression_statement,
    find_function, mark,
};
use crate::langs::rust::ast::expression::RustExpression;
#[flutter_rust_bridge::frb(ignore)]
pub fn check_for_loop(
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
    let (
        Some(RustExpression::For { var: gv, iter: gi, body: gb }),
        Some(RustExpression::For { var: uv, iter: ui, body: ub }),
    ) = (
        g.body.statements.iter().find_map(expression_statement),
        u.body.statements.iter().find_map(expression_statement),
    )
    else {
        d.record_again("Expecting a for loop", None, None);
        return;
    };
    let close = super::utils::close_enough(&gv.text, &uv.text);
    let mut ok = close;
    if close && gv.text != uv.text {
        d.record_good(
            "The loop variable is close enough to the drill",
            Some(uv.line),
            Some(uv.col),
        );
    } else if !ok {
        d.record_hard(
            format!(
                "Expected loop variable `{}` but found `{}`",
                gv.text, uv.text
            ),
            Some(uv.line),
            Some(uv.col),
        );
    }
    ok &= compare_expr(d, gi, ui);
    mark(c, 0, ok);
    mark(c, 1, !ub.statements.is_empty());
    if ub.statements.is_empty() {
        d.record_again("The for loop body statement is missing", None, None);
        return;
    }
    mark(
        c,
        2,
        gb.statements
            .first()
            .zip(ub.statements.first())
            .and_then(|(a, b)| {
                Some(check_expression_print(
                    d,
                    expression_statement(a)?,
                    expression_statement(b)?,
                ))
            })
            .unwrap_or(false),
    );
}
