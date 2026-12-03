use crate::api::diagnostics::Diagnostics;
use crate::api::rust::check::utils::{
    ast, check_expression_print, check_let, compare_expr, expression_statement,
    find_function, mark,
};
use crate::langs::rust::ast::expression::RustExpression;
#[flutter_rust_bridge::frb(ignore)]
pub fn check_while_loop(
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
        d.record_again("Missing the loop variable declaration", None, None);
        return;
    };
    mark(c, 0, check_let(d, gdecl, udecl));
    let (
        Some(RustExpression::While { cond: gc, body: gb }),
        Some(RustExpression::While { cond: uc, body: ub }),
    ) = (
        gs.get(1).and_then(expression_statement),
        us.get(1).and_then(expression_statement),
    )
    else {
        d.record_again(
            "Expecting a while loop after the variable declaration",
            None,
            None,
        );
        return;
    };
    mark(c, 1, compare_expr(d, gc, uc));
    mark(c, 2, !ub.statements.is_empty());
    if ub.statements.is_empty() {
        d.record_again("The while loop body statement is missing", None, None);
        return;
    }
    mark(
        c,
        3,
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
    let update = gb
        .statements
        .get(1)
        .zip(ub.statements.get(1))
        .and_then(|(a, b)| {
            Some(compare_expr(
                d,
                expression_statement(a)?,
                expression_statement(b)?,
            ))
        })
        .unwrap_or(false);
    if !update {
        d.record_again(
            "Missing or incorrect update statement in the while loop",
            None,
            None,
        )
    }
    mark(c, 4, update);
}
