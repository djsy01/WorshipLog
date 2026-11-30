use crate::{db, health, validation};
use serde_json::json;

#[test]
fn prisma_wire_dates_and_nulls() {
    let value = db::row(json!({
        "created_at":"2026-11-29T10:11:12.34",
        "worship_date":"2026-11-29",
        "sheet_music_url":null
    }));
    assert_eq!(
        value,
        json!({
            "createdAt":"2026-11-29T10:11:12.340Z",
            "worshipDate":"2026-11-29T00:00:00.000Z",
            "sheetMusicUrl":null
        })
    );
    assert!(
        chrono::DateTime::parse_from_rfc3339(
            health::check()["timestamp"].as_str().unwrap_or_default()
        )
        .is_ok()
    );
}

#[test]
fn jwt_and_dto_configured_input() -> anyhow::Result<()> {
    let converted = validation::validate(json!({"tempo":"120"}), "?tempo:convertedInt")
        .map_err(|_| anyhow::anyhow!("numeric DTO coercion rejected"))?;
    assert_eq!(converted, json!({"tempo":120}));
    assert!(validation::validate(json!({"tempo":120,"unknown":true}), "?tempo:int").is_err());
    assert!(validation::validate(json!({"when":"2026-13-01"}), "when:date").is_err());
    assert!(validation::validate(json!({"when":"2026-11-01T01:00:00+09:00"}), "when:date").is_ok());
    assert_eq!(crate::auth::bearer("bEARer token"), Some("token"));
    assert_eq!(crate::auth::bearer("Basic token"), None);
    Ok(())
}

#[test]
fn calendar_date_uses_utc_in_database() -> anyhow::Result<()> {
    let date = db::date(Some("2026-11-01T02:00:00+09:00"))
        .map_err(|_| anyhow::anyhow!("valid timestamp rejected"))?;
    assert_eq!(date, chrono::NaiveDate::from_ymd_opt(2026, 10, 31));
    Ok(())
}

#[test]
fn rename_name_is_trimmed_and_bounded() {
    let schema = "name:str,teamName ?description:str";
    let validate = |name| validation::validate(json!({"name": name}), schema).ok();
    assert_eq!(validate("  찬양팀  ".to_owned()), Some(json!({"name": "찬양팀"})));
    assert!(validate("   ".to_owned()).is_none());
    assert!(validate("방".repeat(100)).is_some());
    assert!(validate("방".repeat(101)).is_none());
    assert!(validation::validate(json!({"description": "missing name"}), schema).is_err());
    assert!(validation::validate(json!({"name": 42}), schema).is_err());
}

#[test]
fn rename_authority_comes_from_team_roles() {
    use crate::organizations::manager;

    assert!(manager(Some("leader")));
    assert!(manager(Some("sub_leader")));
    assert!(!manager(Some("member")));
    assert!(!manager(Some("admin")));
    assert!(!manager(None));
}
