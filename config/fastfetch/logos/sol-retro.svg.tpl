<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">
  <defs>
    <linearGradient id="sun" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="@C3@"/><stop offset=".5" stop-color="@C2@"/><stop offset="1" stop-color="@C1@"/></linearGradient>
    <filter id="glow" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="14" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <mask id="stripes">
      <rect width="512" height="512" fill="#fff"/>
      <g fill="#000"><rect y="190" width="512" height="5"/><rect y="212" width="512" height="7"/><rect y="236" width="512" height="10"/><rect y="262" width="512" height="13"/></g>
    </mask>
  </defs>
  <g fill="@C1@"><circle cx="70" cy="80" r="3"/><circle cx="440" cy="60" r="4"/><circle cx="120" cy="170" r="2"/><circle cx="400" cy="160" r="3" fill="@C3@"/><path d="M450 230 l4 10 10 4 -10 4 -4 10 -4 -10 -10 -4 10 -4z" fill="@C2@"/></g>
  <circle cx="256" cy="250" r="150" fill="url(#sun)" mask="url(#stripes)" filter="url(#glow)"/>
  <path d="M0 400 L110 300 L170 350 L250 270 L340 360 L400 320 L512 400 L512 512 L0 512Z" fill="@DARK@"/>
  <path d="M0 400 L110 300 L170 350 L250 270 L340 360 L400 320 L512 400" fill="none" stroke="@C1@" stroke-width="5" stroke-linejoin="round" filter="url(#glow)"/>
  <g stroke="@C1@" stroke-width="2" opacity=".5"><line x1="0" y1="440" x2="512" y2="440"/><line x1="0" y1="475" x2="512" y2="475"/><line x1="256" y1="400" x2="256" y2="512"/><line x1="256" y1="400" x2="80" y2="512"/><line x1="256" y1="400" x2="432" y2="512"/></g>
</svg>
