export const targets = [
  process.env.BASE_A ?? 'http://localhost:3000/api',
  process.env.BASE_B ?? 'http://localhost:3100/api',
].map((url) => url.replace(/\/$/, ''));

export const fixture = {
  admin: 'parity-admin@example.test',
  member: 'parity-member@example.test',
  guest: 'parity-guest@example.test',
  register: 'parity-register@example.test',
  password: 'Parity!2026',
  missing: '00000000-0000-4000-8000-000000000000',
};
