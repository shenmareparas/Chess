import { ArrowUpRightIcon } from "@phosphor-icons/react/dist/ssr/ArrowUpRight";
import { DocsPage, DocsTitle, DocsBody } from 'fumadocs-ui/layouts/flux/page';
import { Board } from './Board';
import { Flux } from './Flux';
import { SiteLinks } from './SiteLinks';

export function SitePage({ home, title, subtitle, intro, sections }) {
  return <Flux sections={sections.map(({id,title}) => ({id,title}))}>
  <DocsPage full breadcrumb={{ enabled: false }} footer={{ enabled: false }}>
    <header id="top">
      <div className="masthead">
        {home ? <a className="help" href="#play">How to play</a> : <a href="/Chess/" className="brand">
          <img src="/Chess/icon.png" width="38" height="38" alt=""/>
          Chess Offline: Play 2 Player
        </a>}
        {home ? <a className="help" href="#support">Support</a> : <a className="store-link" href="https://play.google.com/store/apps/details?id=com.shenmareparas.chess">Google Play<ArrowUpRightIcon aria-hidden="true" size="1.1em" weight="bold" /></a>}
      </div>
      <div className={home ? "hero landing" : "hero"}>
        <div>
          {home && <img className="app-logo" src="/Chess/icon.png" width="120" height="120" alt=""/>}
          {home && <p className="eyebrow">{subtitle}</p>}
          <DocsTitle>{title}</DocsTitle>
          {home ? <>
            <p className="lead">{intro}</p>
            <a className="download" href="https://play.google.com/store/apps/details?id=com.shenmareparas.chess">Get it on Google Play <ArrowUpRightIcon weight="bold"/></a>
          </> : <p>{subtitle}</p>}
        </div>
        {home && <Board/>}
      </div>
      {!home && <p className="intro">{intro}</p>}
    </header>
    <DocsBody>
      {sections.map(({id,title,body}, i) => <section key={id} id={id}>
        <h2><span aria-hidden="true">{i+1}</span>{title}</h2>
        {body}
      </section>)}
    </DocsBody>
    <footer><nav aria-label="Site"><SiteLinks/></nav>Chess Offline: Play 2 Player · Paras Shenmare</footer>
  </DocsPage></Flux>;
}
