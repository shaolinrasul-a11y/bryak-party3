import './globals.css';
import type { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'BRYAK PARTY — игра для компании',
  description: 'Викторина для компании: один экран, телефоны игроков и море азарта.'
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="ru"><body>{children}</body></html>;
}
