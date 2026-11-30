import { useState, type Dispatch, type SetStateAction } from 'react';
import { orgsApi, roomsApi, type Organization } from '@/lib/api';

export type RenameTarget = { orgId: string; name: string; roomId?: string };

export function useTeamRename(
  getToken: () => string | null,
  setOrgs: Dispatch<SetStateAction<Organization[]>>,
) {
  const [target, setTarget] = useState<RenameTarget | null>(null);

  const rename = async (name: string) => {
    if (!target) return;
    const token = getToken();
    if (!token) return;
    const { orgId, roomId } = target;
    if (roomId) {
      const updated = await roomsApi.rename(token, roomId, { name });
      setOrgs((orgs) => orgs.map((org) => org.id === orgId
        ? { ...org, rooms: org.rooms.map((room) => room.id === roomId
          ? { ...room, name: updated.name, description: updated.description }
          : room) }
        : org));
    } else {
      const updated = await orgsApi.rename(token, orgId, { name });
      setOrgs((orgs) => orgs.map((org) => org.id === orgId
        ? { ...org, name: updated.name, description: updated.description }
        : org));
    }
    setTarget(null);
  };

  return { target, setTarget, rename };
}
