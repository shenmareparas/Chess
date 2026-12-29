import { ArrowUpRightIcon } from "@phosphor-icons/react/dist/ssr/ArrowUpRight";
import { DocsPage, DocsTitle, DocsBody } from 'fumadocs-ui/layouts/flux/page';
import { Board } from './Board';
import { Flux } from './Flux';
import { SiteLinks } from './SiteLinks';

export function SitePage({ title, subtitle, intro, sections }) {
  return <Flux sections={sections.map(({id,title}) => ({id,title}))}>
  <DocsPage full breadcrumb={{ enabled: false }} footer={{ enabled: false }}>
    <header id="top">
      <div className="masthead">
        <a href="/Chess/" className="brand"><img src="/Chess/icon.png" width="38" height="38" alt=""/>Chess Offline</a>
        <a className="store-link" href="https://play.google.com/store/apps/details?id=com.shenmareparas.chess">Google Play<ArrowUpRightIcon aria-hidden="true" size="1.1em" weight="bold" /></a>
      </div>
      <div className="hero">
        <div>
          <DocsTitle>{title}</DocsTitle>
          <p>{subtitle}</p>
        </div>
        <Board/>
      </div>
      <p className="intro">{intro}</p>
    </header>
    <DocsBody>
      {sections.map(({id,title,body}, i) => <section key={id} id={id}>
        <h2><span aria-hidden="true">{i+1}</span>{title}</h2>
        {body}
      </section>)}
    </DocsBody>
    <footer><nav aria-label="Site"><SiteLinks/></nav>Chess · Paras Shenmare</footer>
  </DocsPage></Flux>;
}
