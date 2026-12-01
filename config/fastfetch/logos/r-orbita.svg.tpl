<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">
  <defs>
    <linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="@C1@"/><stop offset=".6" stop-color="@C2@"/><stop offset="1" stop-color="@C3@"/></linearGradient>
    <filter id="glow" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="10" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <clipPath id="front"><rect x="0" y="256" width="512" height="256"/></clipPath>
  </defs>
  <g fill="@C1@"><path d="M70 90 l6 16 16 6 -16 6 -6 16 -6 -16 -16 -6 16 -6z"/><circle cx="440" cy="80" r="4"/><circle cx="90" cy="420" r="3" fill="@C3@"/><path d="M440 400 l5 12 12 5 -12 5 -5 12 -5 -12 -12 -5 12 -5z" fill="@C2@"/></g>
  <g transform="rotate(-18 256 256)"><ellipse cx="256" cy="260" rx="225" ry="58" fill="none" stroke="url(#g)" stroke-width="8" opacity=".45"/></g>
  <path d="M190 130 V390 M190 130 H285 A72 72 0 0 1 285 274 H190 M262 274 L340 390" fill="none" stroke="url(#g)" stroke-width="46" stroke-linecap="round" stroke-linejoin="round" filter="url(#glow)"/>
  <g transform="rotate(-18 256 256)"><ellipse cx="256" cy="260" rx="225" ry="58" fill="none" stroke="url(#g)" stroke-width="8" clip-path="url(#front)" filter="url(#glow)"/></g>
  <circle cx="455" cy="205" r="14" fill="@C3@" filter="url(#glow)"/>
</svg>
