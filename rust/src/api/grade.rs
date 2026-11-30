use std::fmt::{Display, Formatter, Result};
use std::ops::Sub;

use crate::core::errors::kind::SyncardsErrorKind;

#[derive(Debug, Copy, Clone, PartialEq, Eq, PartialOrd, Ord)]
pub enum Grade {
    Again = 1, // will not compile (mistake is easily known)
    Hard = 2,  // will not compile (mistake is not easily known)
    Good = 3,  // close enough (can still be parsed without much error)
    Easy = 4,  // no mistakes
}

impl Grade {
    #[flutter_rust_bridge::frb(sync)]
    pub fn to_string(&self) -> String {
        format!("{self}")
    }
}

impl Sub<usize> for Grade {
    type Output = isize;

    fn sub(self, rhs: usize) -> Self::Output {
        (self as isize).wrapping_sub_unsigned(rhs)
    }
}

impl From<&SyncardsErrorKind> for Grade {
    fn from(value: &SyncardsErrorKind) -> Self {
        match value {
            SyncardsErrorKind::SyntaxError { .. } => Self::Again,
            SyncardsErrorKind::CloseToExpectedText { .. } => Self::Good,
            SyncardsErrorKind::ExpectedToken { .. } => Self::Hard,
            SyncardsErrorKind::ExpectedText { .. } => Self::Hard,
            SyncardsErrorKind::ReservedKeyword(_) => Self::Hard,
            SyncardsErrorKind::TrailingComma => Self::Good,
            SyncardsErrorKind::UnexpectedToken { .. } => Self::Hard,
            SyncardsErrorKind::UnexpectedEOF => Self::Hard,
            SyncardsErrorKind::UnmatchedTokenPair(_) => Self::Hard,
            SyncardsErrorKind::Custom(_) => Self::Again,
            SyncardsErrorKind::Unknown => Self::Again,
        }
    }
}

impl Display for Grade {
    fn fmt(&self, f: &mut Formatter<'_>) -> Result {
        write!(f, "{self:?}")
    }
}
