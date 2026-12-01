<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">
  <defs>
    <linearGradient id="sun" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="@C3@"/><stop offset=".5" stop-color="@C2@"/><stop offset="1" stop-color="@C1@"/></linearGradient>
    <filter id="glow" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="12" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <mask id="st"><rect width="512" height="512" fill="#fff"/><g fill="#000"><rect y="300" width="512" height="6"/><rect y="324" width="512" height="9"/><rect y="350" width="512" height="12"/><rect y="378" width="512" height="15"/></g></mask>
  </defs>
  <g fill="@C1@"><circle cx="70" cy="80" r="3"/><circle cx="440" cy="60" r="4"/><circle cx="420" cy="170" r="3" fill="@C3@"/><path d="M80 200 l4 10 10 4 -10 4 -4 10 -4 -10 -10 -4 10 -4z" fill="@C2@"/></g>
  <g filter="url(#glow)" transform="translate(0 -20)"><g mask="url(#st)"><path d="M190 130 V390 M190 130 H285 A72 72 0 0 1 285 274 H190 M262 274 L340 390" fill="none" stroke="url(#sun)" stroke-width="50" stroke-linecap="round" stroke-linejoin="round"/></g></g>
  <g stroke="@C1@" stroke-width="2" opacity=".55"><line x1="40" y1="430" x2="472" y2="430"/><line x1="20" y1="460" x2="492" y2="460"/><line x1="0" y1="495" x2="512" y2="495"/><line x1="256" y1="410" x2="256" y2="512"/><line x1="256" y1="410" x2="100" y2="512"/><line x1="256" y1="410" x2="412" y2="512"/></g>
</svg>
