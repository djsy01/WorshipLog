use crate::error::{Error, Result};
use chrono::{DateTime, Days, Local, NaiveDate, NaiveDateTime, TimeZone, Utc};

pub fn date(input: Option<&str>) -> Result<Option<NaiveDate>> {
    input
        .filter(|s| !s.is_empty())
        .map(|s| {
            parse(s).ok_or_else(|| {
                Error::internal("ISO date cannot be converted by JavaScript Date semantics")
            })
        })
        .transpose()
}

fn parse(s: &str) -> Option<NaiveDate> {
    if let Ok(date) = DateTime::parse_from_rfc3339(s) {
        return Some(date.with_timezone(&Utc).date_naive());
    }
    let (calendar, time) = s.split_once(['T', ' ']).map_or((s, None), |(d, t)| (d, Some(t)));
    let mut parts = calendar.split('-');
    let year = parts.next()?.parse::<i32>().ok()?;
    let month = parts.next().map_or(Some(1), |s| s.parse().ok())?;
    let day = parts.next().map_or(Some(1_u64), |s| s.parse().ok())?;
    if parts.next().is_some() || !(1..=31).contains(&day) {
        return None;
    }
    let date = NaiveDate::from_ymd_opt(year, month, 1)?.checked_add_days(Days::new(day - 1))?;
    let Some(time) = time else {
        return Some(date);
    };
    let time = time.replace(',', ".");
    if matches!(time.as_str(), "24:00" | "24:00:00" | "24:00Z" | "24:00:00Z") {
        return date.succ_opt();
    }
    let candidate = format!("{date}T{time}");
    for format in ["%Y-%m-%dT%H:%M:%S%.f%#z", "%Y-%m-%dT%H:%M%#z"] {
        if let Ok(date) = DateTime::parse_from_str(&candidate, format) {
            return Some(date.with_timezone(&Utc).date_naive());
        }
    }
    for format in ["%Y-%m-%dT%H:%M:%S%.f", "%Y-%m-%dT%H:%M"] {
        if let Ok(date) = NaiveDateTime::parse_from_str(&candidate, format) {
            return Local
                .from_local_datetime(&date)
                .earliest()
                .map(|d| d.with_timezone(&Utc).date_naive());
        }
    }
    None
}

mod validation;
pub use validation::is_iso;
