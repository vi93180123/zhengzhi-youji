import {origin} from '../components/Seo'
export async function getServerSideProps({req,res}){
 const production=req.headers.host==='zhengzhi-youji.vercel.app'
 res.setHeader('Content-Type','text/plain; charset=utf-8')
 res.setHeader('Cache-Control','public, max-age=300')
 res.end(production?'User-agent: *\nAllow: /\nDisallow: /api/\nSitemap: '+origin+'/sitemap.xml\n':'User-agent: *\nDisallow: /\n')
 return {props:{}}
}
export default function Robots(){return null}
