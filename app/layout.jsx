import { RootProvider } from 'fumadocs-ui/provider/next';
import './style.css';

export const metadata = {
  title: 'Chess Offline: Play 2 Player',
  description: 'Play chess offline with a friend on one device or challenge Stockfish 19.',
  icons: { icon: '/Chess/icon.png' },
};

export default function Layout({ children }) {
  return <html lang="en" suppressHydrationWarning>
    <body>
      <RootProvider theme={{ disableTransitionOnChange: false }} search={{ enabled: false }}>
        {children}
      </RootProvider>
    </body>
  </html>;
}
