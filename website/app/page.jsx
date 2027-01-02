import { SitePage } from './SitePage';

export default function Home() {
  return <SitePage home title="Chess Offline: Play 2 Player" subtitle="Vs. Stockfish 19 · Local PvP"
    intro="Play offline on one phone. Your game saves automatically, so you can pick up where you left off."
    sections={[
      { id:'play', title:'Start a game', body:<>
        <p>Pass the phone between moves for a two-player match. Playing solo? Pick a difficulty level and let Stockfish play the other side.</p>
      </> },
      { id:'preferences', title:'Set your pace', body:<p>Choose a time control, switch the board colors or try a different piece set. If you need a break, the app saves your game so you can pick up where you left off.</p> },
      { id:'support', title:'Help and information', body:<p>Read the <a href="/Chess/privacy-policy.html">Privacy Policy</a> and <a href="/Chess/terms-of-use.html">Terms of Use</a>. For support, email <a href="mailto:shenmareparas@gmail.com">shenmareparas@gmail.com</a>.</p> },
    ]}/>;
}
