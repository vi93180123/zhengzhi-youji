export async function getServerSideProps({res}){
 const p=process.env.NEXT_PUBLIC_ADSENSE_PUBLISHER||''
 res.setHeader('Content-Type','text/plain; charset=utf-8')
 if(/^ca-pub-\d{16}$/.test(p))res.end('google.com, '+p.slice(3)+', DIRECT, f08c47fec0942fa0\n')
 else{res.statusCode=404;res.end('# AdSense publisher not configured\n')}
 return {props:{}}
}
export default function AdsTxt(){return null}
