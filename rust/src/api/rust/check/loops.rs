use crate::api::diagnostics::Diagnostics;
use crate::api::rust::check::utils::{
    ast, check_expression_print, expression_statement, find_function, mark,
};
use crate::langs::rust::ast::expression::RustExpression;
use crate::langs::rust::ast::statement::RustStatement;
#[flutter_rust_bridge::frb(ignore)]
pub fn check_loop(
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
    let (Some(RustExpression::Loop(gb)), Some(RustExpression::Loop(ub))) = (
        g.body.statements.iter().find_map(expression_statement),
        u.body.statements.iter().find_map(expression_statement),
    ) else {
        d.record_again("Expecting an infinite `loop` expression", None, None);
        return;
    };
    mark(c, 0, true);
    mark(c, 1, !ub.statements.is_empty());
    if ub.statements.is_empty() {
        d.record_again("The loop body statement is missing", None, None);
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
    let passed = matches!(gb.statements.get(1), Some(RustStatement::Break))
        && matches!(ub.statements.get(1), Some(RustStatement::Break));
    if !passed {
        d.record_again("Expected `break` after the print call", None, None)
    }
    mark(c, 3, passed);
}
