<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">
  <defs>
    <linearGradient id="visor" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="@C3@"/><stop offset=".5" stop-color="@C2@"/><stop offset="1" stop-color="@C1@"/></linearGradient>
    <radialGradient id="shell" cx="40%" cy="30%" r="80%"><stop offset="0" stop-color="#f2f2f2"/><stop offset="1" stop-color="#9a9a9a"/></radialGradient>
    <filter id="glow" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="9" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <clipPath id="vc"><rect x="146" y="176" width="220" height="150" rx="75"/></clipPath>
  </defs>
  <g fill="@C1@"><path d="M70 100 l6 16 16 6 -16 6 -6 16 -6 -16 -16 -6 16 -6z"/><circle cx="440" cy="90" r="4"/><circle cx="460" cy="300" r="3" fill="@C3@"/><circle cx="60" cy="330" r="3" fill="@C2@"/></g>
  <rect x="246" y="58" width="20" height="50" rx="8" fill="#bdbdbd"/><circle cx="256" cy="52" r="14" fill="@C3@" filter="url(#glow)"/>
  <path d="M120 470 q0 -90 136 -90 q136 0 136 90z" fill="url(#shell)"/>
  <circle cx="256" cy="250" r="150" fill="url(#shell)"/>
  <rect x="146" y="176" width="220" height="150" rx="75" fill="url(#visor)" filter="url(#glow)"/>
  <g clip-path="url(#vc)">
    <circle cx="300" cy="230" r="34" fill="@C3@" opacity=".9"/>
    <path d="M146 300 L200 262 L240 290 L290 250 L366 300 L366 330 L146 330Z" fill="@DARK@" opacity=".85"/>
    <g fill="#fff"><circle cx="190" cy="205" r="3"/><circle cx="230" cy="220" r="2"/><circle cx="335" cy="200" r="2"/></g>
    <path d="M170 196 q30 -16 60 -12" stroke="#fff" stroke-width="8" fill="none" stroke-linecap="round" opacity=".6"/>
  </g>
  <rect x="146" y="176" width="220" height="150" rx="75" fill="none" stroke="#7a7a7a" stroke-width="8"/>
</svg>
