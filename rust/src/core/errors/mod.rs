use std::fmt::{Display, Formatter, Result};

use crate::core::errors::kind::SyncardsErrorKind;

pub mod kind;

#[derive(Default, Debug, Clone, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct SyncardsError {
    pub kind: SyncardsErrorKind,
    pub line: usize,
    pub col: usize,
}

impl SyncardsError {
    pub fn new(kind: SyncardsErrorKind, line: usize, col: usize) -> Self {
        Self { kind, line, col }
    }

    pub fn syntax_error(
        reason: impl Into<String>,
        line: usize,
        col: usize,
    ) -> Self {
        Self::new(SyncardsErrorKind::SyntaxError(reason.into()), line, col)
    }

    pub fn close_to_expected_text(
        expected: impl Into<String>,
        found: impl Into<String>,
        line: usize,
        col: usize,
    ) -> Self {
        Self::new(
            SyncardsErrorKind::CloseToExpectedText {
                expected: expected.into(),
                found: found.into(),
            },
            line,
            col,
        )
    }

    pub fn expected_token(
        expected: impl Into<String>,
        found: impl Into<String>,
        line: usize,
        col: usize,
    ) -> Self {
        Self::new(
            SyncardsErrorKind::ExpectedToken {
                expected: expected.into(),
                found: found.into(),
            },
            line,
            col,
        )
    }

    pub fn expected_text(
        expected: impl Into<String>,
        found: impl Into<String>,
        line: usize,
        col: usize,
    ) -> Self {
        Self::new(
            SyncardsErrorKind::ExpectedText {
                expected: expected.into(),
                found: found.into(),
            },
            line,
            col,
        )
    }

    pub fn reserved_keyword(
        keyword: impl Into<String>,
        line: usize,
        col: usize,
    ) -> Self {
        Self::new(SyncardsErrorKind::ReservedKeyword(keyword.into()), line, col)
    }

    pub fn trailing_comma(line: usize, col: usize) -> Self {
        Self::new(SyncardsErrorKind::TrailingComma, line, col)
    }

    pub fn unexpected_token(
        token: impl Into<String>,
        line: usize,
        col: usize,
    ) -> Self {
        Self::new(SyncardsErrorKind::UnexpectedToken(token.into()), line, col)
    }

    pub fn unexpected_eof(line: usize, col: usize) -> Self {
        Self::new(SyncardsErrorKind::UnexpectedEOF, line, col)
    }

    pub fn unmatched_token_pair(
        token: impl Into<String>,
        line: usize,
        col: usize,
    ) -> Self {
        Self::new(
            SyncardsErrorKind::UnmatchedTokenPair(token.into()),
            line,
            col,
        )
    }

    pub fn custom(reason: impl Into<String>, line: usize, col: usize) -> Self {
        Self::new(SyncardsErrorKind::Custom(reason.into()), line, col)
    }
}

impl Display for SyncardsError {
    fn fmt(&self, f: &mut Formatter<'_>) -> Result {
        write!(f, "[{}:{}] {}", self.line, self.col, self.kind)
    }
}
