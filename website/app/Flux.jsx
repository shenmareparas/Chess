'use client';

import { DocsLayout } from 'fumadocs-ui/layouts/flux';
import { ArrowUp, List, Moon, Sun } from 'lucide-react';
import { useTheme } from 'next-themes';
import { SiteLinks } from './SiteLinks';

function Panel({ sections }) {
  const { resolvedTheme, setTheme } = useTheme();
  return <nav aria-label="Page navigation" className="dock">
    <button popoverTarget="contents"><List size={19}/> Contents</button>
    <div id="contents" popover="auto">
      <SiteLinks/><hr/>
      {sections.map(({ id, title }, i) =>
        <a key={id} href={'#'+id} onClick={event => event.currentTarget.parentElement.hidePopover()}>
          <span>{String(i+1).padStart(2,'0')}</span>{title}
        </a>)}
    </div>
    <button className="theme-toggle" aria-label="Toggle color theme" onClick={() => setTheme(resolvedTheme === 'dark' ? 'light' : 'dark')}>
      <Moon size={18} className="dark:hidden"/><Sun size={18} className="hidden dark:block"/>
    </button>
    <a href="#top" aria-label="Back to top"><ArrowUp size={19}/></a>
  </nav>;
}

export function Flux({ children, sections }) {
  return <DocsLayout tree={{ name: 'Chess', children: [] }} sidebar={{ enabled: false }}
    renderNavigationPanel={() => <Panel sections={sections}/>}>
    {children}
  </DocsLayout>;
}
