use crate::{
    db::{id, required, row, rows},
    error::{Error, Result, deleted},
    routes::Context,
};
use serde_json::{Value, json};

mod read;
mod write;

pub async fn handle(op: &str, ctx: Context) -> Result {
    match op {
        "list" => read::list(&ctx).await,
        "comments" => read::comments(&ctx).await,
        "create" => write::post(&ctx).await,
        "comment" => write::comment(&ctx).await,
        "delete" | "deleteComment" => write::remove(&ctx, op == "deleteComment").await,
        _ => Err(Error::internal("unknown posts operation")),
    }
}

fn format(mut value: Value, user: &str, sanitize: bool) -> Value {
    let own = value["userId"] == user;
    let anonymous = value["isAnonymous"] == true && !own;
    value["author"] = if anonymous { json!("익명") } else { value["user"]["name"].clone() };
    value["isMine"] = json!(own);
    if let Some(fields) = value.as_object_mut() {
        fields.shift_remove("user");
        if anonymous {
            fields.insert("userId".to_owned(), json!(""));
            if fields.contains_key("meditationId") {
                fields.insert("meditationId".to_owned(), Value::Null);
            }
        }
        if sanitize && let Some(url) = fields.get_mut("fileUrl") {
            *url = crate::db::attachment(url);
        }
    }
    value
}

const POST: &str = "to_jsonb(p) || jsonb_build_object('user',jsonb_build_object('name',u.name),'meditation',(SELECT jsonb_build_object('book',book,'chapter',chapter,'verse',verse,'content',content) FROM meditations WHERE id=p.meditation_id))";
const COUNT: &str =
    "jsonb_build_object('comments',(SELECT count(*) FROM comments WHERE post_id=p.id))";

fn post_shape(v: Value, user: &str, sanitize: bool) -> Value {
    let mut v = row(v);
    if let Some(fields) = v.as_object_mut()
        && let Some(count) = fields.shift_remove("commentCount")
    {
        fields.insert("_count".to_owned(), count);
    }
    format(v, user, sanitize)
}
