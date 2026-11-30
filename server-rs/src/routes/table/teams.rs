use super::*;

pub const ROUTES: &[Entry] = spec! {
    POST "/organizations" => "organizations.create" [Required, "name:str ?description:str"];
    GET "/organizations" => "organizations.list" [Required, ""];
    GET "/organizations/invites" => "organizations.invites" [Required, ""];
    GET "/organizations/{id}" => "organizations.one" [Required, ""];
    PATCH "/organizations/{id}" => "organizations.rename" [Required, "name:str,teamName ?description:str"];
    DELETE "/organizations/{id}" => "organizations.delete" [Required, ""];
    POST "/organizations/{id}/invite" => "organizations.invite" [Required, ""];
    POST "/organizations/{id}/invite-email" => "organizations.inviteEmail" [Required, "email:invite"];
    POST "/organizations/join/{token}" => "organizations.join" [Required, ""];
    POST "/organizations/invites/{inviteId}/accept" => "organizations.accept" [Required, ""];
    POST "/organizations/invites/{inviteId}/reject" => "organizations.reject" [Required, ""];
    DELETE "/organizations/{id}/leave" => "organizations.leave" [Required, ""];
    DELETE "/organizations/{id}/members/{memberId}" => "organizations.kick" [Required, ""];
    PATCH "/organizations/{id}/members/{memberId}/transfer" => "organizations.transfer" [Required, ""];
    PATCH "/organizations/{id}/members/{memberId}/sub-leader" => "organizations.sub" [Required, "isSubLeader:bool"];
    POST "/rooms" => "rooms.create" [Required, "orgId:uuid name:str ?description:str"];
    GET "/rooms" => "rooms.list" [Required, ""];
    PATCH "/rooms/{id}" => "rooms.rename" [Required, "name:str,teamName ?description:str"];
    DELETE "/rooms/{id}" => "rooms.delete" [Required, ""];
    GET "/rooms/stream/org" => "rooms.stream" [Required, ""];
    GET "/rooms/{id}/stream" => "rooms.stream" [Required, ""];
    GET "/rooms/{id}/messages" => "rooms.messages" [Required, ""];
    POST "/rooms/{id}/messages" => "rooms.message" [Required, "content:str ?fileUrl:url"];
    DELETE "/rooms/{id}/messages/{messageId}" => "rooms.deleteMessage" [Required, ""];
    GET "/rooms/{id}/contis" => "rooms.contis" [Required, ""];
};
