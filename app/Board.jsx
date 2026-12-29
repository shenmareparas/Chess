// Italian Game after 1.e4 e5 2.Nf3 Nc6 3.Bc4, using the app's Classic set.
const ranks = ['r.bqkbnr','pppp.ppp','..n.....','....p...','..B.P...','.....N..','PPPP.PPP','RNBQK..R'];
const pieces = { k:'king', q:'queen', b:'bishop', n:'knight', r:'rook', p:'pawn' };

export function Board() {
  return <div className="board" aria-hidden="true">
    <svg viewBox="0 0 800 800">
      {ranks.flatMap((rank, y) => [...rank].map((piece, x) => {
        const type = pieces[piece.toLowerCase()];
        return <g key={y*8+x} transform={`translate(${100*x} ${100*y})`}>
          <rect width="100.5" height="100.5" fill={(x+y)%2 ? 'var(--dark-square)' : 'var(--light-square)'}/>
          {type && <image href={`/Chess/${type}.webp`} width="100" height="100"
            style={{filter:piece === piece.toLowerCase() ? 'invert(1) contrast(.8)' : undefined}}/>}
        </g>;
      }))}
    </svg>
  </div>;
}
