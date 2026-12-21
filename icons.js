const paths={
  sliders:'<path d="M3 6h4m4 0h10M3 12h10m4 0h4M3 18h3m4 0h11"/><circle cx="9" cy="6" r="2"/><circle cx="15" cy="12" r="2"/><circle cx="8" cy="18" r="2"/>',
  close:'<path d="m6 6 12 12M18 6 6 18"/>',
  down:'<path d="m5 9 7 7 7-7"/>',
  keyboard:'<rect x="2" y="5" width="20" height="14" rx="3"/><path d="M6 9h.1M10 9h.1M14 9h.1M18 9h.1M6 12h.1M10 12h.1M14 12h.1M18 12h.1M8 15h8"/>',
  expand:'<path d="M4 9V4h5m6 0h5v5m0 6v5h-5m-6 0H4v-5"/>',
  contract:'<path d="M9 4v5H4m16 0h-5V4M4 15h5v5m6 0v-5h5"/>',
  reset:'<path d="M3.5 4.8v5h5M4 9a8.5 8.5 0 1 1 0 6"/>',
  dice:'<g transform="rotate(15 12 12)"><rect x="3.5" y="3.5" width="17" height="17" rx="4"/><path d="M8 8h.15M16 8h.15M12 12h.15M8 16h.15M16 16h.15" stroke-width="2.6"/></g>',
  mouse:'<rect x="5" y="2" width="14" height="20" rx="7"/><path d="M12 6v4"/>',
  prev:'<path fill="currentColor" d="M18 5.5 8.5 12l9.5 6.5Z"/><path stroke-width="2.3" d="M5.5 5.5v13"/>',
  next:'<path fill="currentColor" d="M6 5.5 15.5 12 6 18.5Z"/><path stroke-width="2.3" d="M18.5 5.5v13"/>',
  pause:'<g fill="currentColor" stroke="none"><rect x="5.4" y="4" width="4.8" height="16" rx="1.3"/><rect x="13.8" y="4" width="4.8" height="16" rx="1.3"/></g>',
  play:'<path fill="currentColor" d="m7 4 12 8-12 8Z"/>',
  camera:'<path d="M4.5 7h3L9.2 4.5h5.6L16.5 7h3a2.5 2.5 0 0 1 2.5 2.5v8a2.5 2.5 0 0 1-2.5 2.5h-15A2.5 2.5 0 0 1 2 17.5v-8A2.5 2.5 0 0 1 4.5 7Z"/><circle cx="12" cy="13" r="3.6"/>',
  hide:'<path d="m3 3 18 18M10 5.3a11 11 0 0 1 2-.2c5 0 8 3.9 10 6.9a21 21 0 0 1-3 3.8m-3.1 2.1a9 9 0 0 1-3.9 1C7 18.9 3.6 15 2 12a20 20 0 0 1 4.5-5.2M10 10a3 3 0 0 0 4 4"/>',
  eye:'<path d="M2 12Q12 -2 22 12 12 26 2 12Z"/><circle cx="12" cy="12" r="3"/>',
  check:'<path d="m5 12 4 4 10-10"/>'
};
export const icon=name=>`<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${paths[name]}</svg>`;
