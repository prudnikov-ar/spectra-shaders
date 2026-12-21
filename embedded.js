// Only the standalone HTML contains an inline copy of the assets.
const payload = document.getElementById('embedded');
export const embedded = payload ? JSON.parse(payload.textContent) : null;
