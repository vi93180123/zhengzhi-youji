import {origin} from '../components/Seo'
export async function getServerSideProps({res}){
 const paths=['/','/?view=news&region=US','/?view=news&region=WORLD','/?view=directory','/?view=rules','/about','/privacy']
 const xml='<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'+paths.map(p=>'<url><loc>'+origin+p.replaceAll('&','&amp;')+'</loc></url>').join('')+'</urlset>'
 res.setHeader('Content-Type','application/xml; charset=utf-8');res.setHeader('Cache-Control','public, max-age=300');res.end(xml);return {props:{}}
}
export default function Sitemap(){return null}
