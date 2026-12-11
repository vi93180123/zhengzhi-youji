import {useEffect,useState} from 'react'
import Script from 'next/script'
const publisher=process.env.NEXT_PUBLIC_ADSENSE_PUBLISHER||''
const slots={rail:process.env.NEXT_PUBLIC_ADSENSE_RAIL_SLOT||'',feed:process.env.NEXT_PUBLIC_ADSENSE_FEED_SLOT||''}
// Serving remains disabled until site approval, hosting eligibility, consent and category controls are configured.
export default function AdPlacement({placement='rail'}){
 const [ready,setReady]=useState(false),[mounted,setMounted]=useState(false)
 const slot=slots[placement]||''
 useEffect(()=>{setMounted(true)},[])
 const live=mounted&&process.env.NEXT_PUBLIC_ADSENSE_ENABLED==='true'&&process.env.NEXT_PUBLIC_ADSENSE_COMPLIANCE_READY==='true'&&/^ca-pub-\d{16}$/.test(publisher)&&/^\d+$/.test(slot)&&window.location.hostname==='zhengzhi-youji.vercel.app'
 useEffect(()=>{if(live&&ready){try{(window.adsbygoogle=window.adsbygoogle||[]).push({})}catch{}}},[live,ready,slot])
 if(live)return <section className={'adPlacement adPlacement-'+placement} aria-label="廣告"><span className="adLabel">廣告</span><Script id="civic-adsense" strategy="afterInteractive" src={'https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client='+publisher} crossOrigin="anonymous" onReady={()=>setReady(true)}/><ins className="adsbygoogle" style={{display:'block'}} data-ad-client={publisher} data-ad-slot={slot} data-ad-format="auto" data-full-width-responsive="true"/></section>
 return <section className={'adPlacement adPlacement-'+placement} aria-label="尚未啟用的廣告版位"><div className="adLabel">ADVERTISEMENT / 廣告版位</div><div className="adMock"><span>{placement==='rail'?'側欄展示廣告':'內容間展示廣告'}</span><small>尚未啟用 · 不會載入第三方廣告</small></div></section>
}
