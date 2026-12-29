'use client';

import { useEffect, useState } from 'react';
import { ChevronLeft, ChevronRight, Play, Pause, RotateCcw } from 'lucide-react';

const start = 'rnbqkbnrpppppppp' + '.'.repeat(32) + 'PPPPPPPPRNBQKBNR';
const pieces = { k:'king', q:'queen', b:'bishop', n:'knight', r:'rook', p:'pawn' };
// Squares are indexed from a8. Each moving piece moves once in this opening.
const moves = [
  [52, 36, '1. e4'], [12, 28, 'e5'], [62, 45, '2. Nf3'],
  [1, 18, 'Nc6'], [61, 34, '3. Bc4'],
];

export function Board() {
  const [step, setStep] = useState(0);
  const [playing, setPlaying] = useState(false);
  const finished = step === moves.length;

  useEffect(() => {
    if (!playing) return;
    const timer = setTimeout(() => {
      setStep(step + 1);
      if (step + 1 === moves.length) setPlaying(false);
    }, 900);
    return () => clearTimeout(timer);
  }, [playing, step]);

  function seek(position) {
    setPlaying(false);
    setStep(position);
  }

  const last = moves[step - 1];
  return <figure className="demo" aria-label="Italian Game opening demonstration">
    <div className="squares" aria-hidden="true">
      {[...start].map((piece, i) => {
        const move = moves.slice(0, step).find(([from]) => from === i);
        const dest = move?.[1] ?? i;
        return <div key={i} className={(i + Math.floor(i/8)) % 2 ? 'black-square' : ''}>
          {last?.includes(i) && <span/>}
          {piece !== '.' && <img alt="" draggable="false" src={'/Chess/'+pieces[piece.toLowerCase()]+'.webp'}
            style={{
              transform: 'translate('+100*(dest%8-i%8)+'%, '+100*((dest>>3)-(i>>3))+'%)',
              filter: piece === piece.toLowerCase() ? 'invert(1) contrast(.8)' : undefined,
            }}/>}
        </div>;
      })}
    </div>
    <figcaption>
      <div>Italian Game<small aria-live="polite">{last ? moves.slice(0,step).map(m => m[2]).join(' ') : 'Starting position'}</small></div>
      <button aria-label="Previous move" disabled={!step} onClick={() => seek(step-1)}><ChevronLeft/></button>
      <button aria-label={finished ? 'Replay opening' : playing ? 'Pause opening' : 'Play opening'}
        onClick={() => { if (finished) setStep(0); setPlaying(!playing); }}>
        {finished ? <RotateCcw/> : playing ? <Pause/> : <Play/>}
      </button>
      <button aria-label="Next move" disabled={finished} onClick={() => seek(step+1)}><ChevronRight/></button>
    </figcaption>
  </figure>;
}
