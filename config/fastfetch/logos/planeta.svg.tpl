<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">
  <defs>
    <radialGradient id="pl" cx="38%" cy="32%" r="75%">
      <stop offset="0" stop-color="@C1@"/><stop offset=".55" stop-color="@C2@"/><stop offset="1" stop-color="@DARK@"/>
    </radialGradient>
    <linearGradient id="rg" x1="0" x2="1"><stop offset="0" stop-color="@C3@"/><stop offset=".5" stop-color="@C1@"/><stop offset="1" stop-color="@C2@"/></linearGradient>
    <filter id="glow" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="10" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <clipPath id="front"><rect x="0" y="256" width="512" height="256"/></clipPath>
  </defs>
  <g fill="@C1@">
    <path d="M70 90 l6 16 16 6 -16 6 -6 16 -6 -16 -16 -6 16 -6z"/>
    <path d="M430 400 l5 12 12 5 -12 5 -5 12 -5 -12 -12 -5 12 -5z" fill="@C3@"/>
    <circle cx="420" cy="80" r="4"/><circle cx="110" cy="420" r="3"/><circle cx="460" cy="190" r="3" fill="@C2@"/><circle cx="50" cy="270" r="3" fill="@C3@"/>
  </g>
  <g transform="rotate(-22 256 256)">
    <ellipse cx="256" cy="256" rx="215" ry="52" fill="none" stroke="url(#rg)" stroke-width="12" opacity=".55"/>
    <circle cx="256" cy="256" r="125" fill="url(#pl)" filter="url(#glow)"/>
    <path d="M150 220 q106 -28 212 0" stroke="@DARK@" stroke-width="10" fill="none" opacity=".25"/>
    <path d="M140 285 q116 30 232 0" stroke="@DARK@" stroke-width="14" fill="none" opacity=".2"/>
    <ellipse cx="256" cy="256" rx="215" ry="52" fill="none" stroke="url(#rg)" stroke-width="12" clip-path="url(#front)" filter="url(#glow)"/>
  </g>
  <circle cx="400" cy="140" r="22" fill="@C3@" filter="url(#glow)"/>
</svg>
