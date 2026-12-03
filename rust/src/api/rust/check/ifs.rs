use crate::api::diagnostics::Diagnostics;
use crate::api::rust::check::utils::{
    ast, check_expression_print, compare_expr, expression_statement,
    find_function, mark,
};
use crate::langs::rust::ast::expression::RustExpression;

#[flutter_rust_bridge::frb(ignore)]
pub fn check_if_statement(
    diagnostics: &mut Diagnostics,
    conditions: &mut [(bool, String)],
    generated: &str,
    user: &str,
) {
    let (g, ge) = ast(generated);
    let (u, ue) = ast(user);
    if !ue.is_empty() {
        diagnostics.d.extend(ue.d);
        return;
    }
    if !ge.is_empty() {
        diagnostics.record_again(
            "The generated drill answer could not be parsed",
            None,
            None,
        );
        return;
    }
    let (Some(g), Some(u)) =
        (find_function(&g, "main"), find_function(&u, "main"))
    else {
        diagnostics.record_again(
            "Could not find the `main` function",
            None,
            None,
        );
        return;
    };
    let (
        Some(RustExpression::If { cond: gc, r#then: gt, r#else: Some(gelse) }),
        Some(RustExpression::If { cond: uc, r#then: ut, r#else: Some(uel) }),
    ) = (
        g.body.statements.iter().find_map(expression_statement),
        u.body.statements.iter().find_map(expression_statement),
    )
    else {
        diagnostics.record_again(
            "Expecting an if statement with an else block",
            None,
            None,
        );
        return;
    };
    mark(conditions, 0, compare_expr(diagnostics, gc, uc));
    mark(conditions, 1, !ut.statements.is_empty());
    if ut.statements.is_empty() {
        diagnostics.record_again(
            "The if block statement is missing",
            None,
            None,
        );
    }
    mark(
        conditions,
        2,
        gt.statements
            .first()
            .zip(ut.statements.first())
            .and_then(|(a, b)| {
                Some(check_expression_print(
                    diagnostics,
                    expression_statement(a)?,
                    expression_statement(b)?,
                ))
            })
            .unwrap_or(false),
    );
    mark(conditions, 3, true);
    mark(
        conditions,
        4,
        !uel.statements.is_empty()
            && gelse
                .statements
                .first()
                .zip(uel.statements.first())
                .and_then(|(a, b)| {
                    Some(check_expression_print(
                        diagnostics,
                        expression_statement(a)?,
                        expression_statement(b)?,
                    ))
                })
                .unwrap_or(false),
    );
    if uel.statements.is_empty() {
        diagnostics.record_again(
            "The else block statement is missing",
            None,
            None,
        );
    }
}
