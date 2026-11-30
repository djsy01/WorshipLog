import { useState } from 'react';
interface Props {
  title?: string;
  label?: string;
  initialName?: string;
  onSubmit: (name: string) => Promise<void>;
  onClose: () => void;
}

export function TeamNameModal({ title = '채팅방 만들기', label = '채팅방 이름', initialName, onSubmit, onClose }: Props) {
  const [name, setName] = useState(initialName ?? '');
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const renaming = initialName !== undefined;

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    const trimmed = name.trim();
    if (!trimmed || saving) return;
    if (renaming && [...trimmed].length > 100) {
      setError('이름은 100자 이내로 입력해 주세요.');
      return;
    }
    setError('');
    setSaving(true);
    try {
      await onSubmit(trimmed);
    } catch (e) {
      setError(e instanceof Error ? e.message : '저장에 실패했습니다.');
    } finally {
      setSaving(false);
    }
  };
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4">
      <div role="dialog" aria-modal="true" aria-labelledby="team-name-title" className="w-full max-w-sm rounded-2xl bg-white p-6 dark:bg-gray-900">
        <h2 id="team-name-title" className="mb-4 text-base font-bold text-gray-900 dark:text-white">{title}</h2>
        <form onSubmit={handleSubmit} className="space-y-3">
          <input
            autoFocus
            value={name}
            onChange={(e) => setName(e.target.value)}
            placeholder={label}
            aria-label={label}
            className="w-full rounded-xl border border-gray-200 px-4 py-2.5 text-sm outline-none focus:border-violet-400 dark:border-gray-700 dark:bg-gray-800 dark:text-white"
          />
          {error && <p role="alert" className="text-sm text-red-600 dark:text-red-400">{error}</p>}
          <div className="flex gap-2 pt-1">
            <button type="button" onClick={onClose} disabled={saving} className="flex-1 rounded-xl border border-gray-200 py-2.5 text-sm text-gray-600 dark:border-gray-700 dark:text-gray-400">
              취소
            </button>
            <button type="submit" disabled={!name.trim() || saving} className="flex-1 rounded-xl bg-violet-600 py-2.5 text-sm font-semibold text-white hover:bg-violet-700 disabled:opacity-50">
              {renaming ? (saving ? '저장 중...' : '저장') : (saving ? '생성 중...' : '만들기')}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
