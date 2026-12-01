<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">
  <defs>
    <linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="@C1@"/><stop offset="1" stop-color="@C2@"/></linearGradient>
    <filter id="glow" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="8" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
  </defs>
  <path d="M256 36 L446 146 V366 L256 476 L66 366 V146Z" fill="@DARK@" stroke="url(#g)" stroke-width="10" stroke-linejoin="round" filter="url(#glow)"/>
  <path d="M256 66 L420 161 V351 L256 446 L92 351 V161Z" fill="none" stroke="@C2@" stroke-width="2" opacity=".5"/>
  <g transform="translate(256 260) scale(.82) translate(-265 -260)"><path d="M190 130 V390 M190 130 H285 A72 72 0 0 1 285 274 H190 M262 274 L340 390" fill="none" stroke="url(#g)" stroke-width="42" stroke-linecap="round" stroke-linejoin="round"/></g>
  <circle cx="380" cy="150" r="9" fill="@C3@" filter="url(#glow)"/>
</svg>
