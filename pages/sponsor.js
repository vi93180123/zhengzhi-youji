import Head from 'next/head'
import Brand from '../components/Brand'
import Link from 'next/link'
import {SponsorInquiry} from '../components/SponsorInquiry'
export default function Sponsor(){return <><Head><title>商業合作｜政治有跡</title><meta name="robots" content="noindex,follow"/></Head><header className="top"><nav className="nav"><Brand/><Link href="/support">返回贊助頁</Link></nav></header><main className="wrap"><section className="hero"><div className="eyebrow">COMMERCIAL SPONSORSHIP</div><h1>非政治商業合作</h1><p>獨立、自願觀看的約一分鐘商業影片。合作與政治資訊審核分離。</p></section><SponsorInquiry/></main></>}
