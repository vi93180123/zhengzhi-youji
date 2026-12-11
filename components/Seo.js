import Head from 'next/head'
export const origin='https://zhengzhi-youji.vercel.app'
const names={TW:'台灣',US:'美國',WORLD:'國際'}
export function civicMeta({view,region,person,party}){
 const r=names[region]||names.TW
 if(person)return {title:person.name+'｜政治有跡',description:'查閱'+person.name+'的公開職務資料、原始來源與公共議題導讀。',path:'/?person='+encodeURIComponent(person.id),noindex:true}
 if(party)return {title:party+'｜政治有跡',description:'查閱政黨及政治人物公開資料。',path:'/?party='+encodeURIComponent(party),noindex:true}
 if(['account','admin','media','media-account'].includes(view))return {title:'政治有跡｜會員與管理服務',description:'政治有跡會員服務。',path:'/',noindex:true}
 if(view==='directory')return {title:'台灣政黨與政治人物資料庫｜政治有跡',description:'依政黨查找政治人物、公開職務與資料來源。',path:'/?view=directory'}
 if(view==='rules')return {title:'平台守則與編輯原則｜政治有跡',description:'政治有跡的資料來源、審核、更正、隱私與公共討論原則。',path:'/?view=rules'}
 return {title:r+'政治與公共政策時事｜政治有跡',description:'查閱'+r+'政治時事、官方文件、政府施政與歷史公共政策資料，保留原始來源和日期。',path:region==='US'||region==='WORLD'?'/?view=news&region='+region:'/'}
}
export default function Seo({title,description,path='/',noindex=false}){
 const url=origin+path
 const verification=process.env.NEXT_PUBLIC_GOOGLE_SITE_VERIFICATION||''
 const publisher=process.env.NEXT_PUBLIC_ADSENSE_PUBLISHER||''
 return <Head><title>{title}</title><meta name="description" content={description}/><link rel="canonical" href={url}/><meta name="robots" content={noindex?'noindex,follow':'index,follow,max-image-preview:large'}/><meta property="og:type" content="website"/><meta property="og:locale" content="zh_TW"/><meta property="og:site_name" content="政治有跡"/><meta property="og:title" content={title}/><meta property="og:description" content={description}/><meta property="og:url" content={url}/><meta property="og:image" content={origin+'/brand/civic-logo.webp'}/><meta name="twitter:card" content="summary"/><meta name="twitter:title" content={title}/><meta name="twitter:description" content={description}/><meta name="twitter:image" content={origin+'/brand/civic-logo.webp'}/>{/^[A-Za-z0-9_-]{10,150}$/.test(verification)&&<meta name="google-site-verification" content={verification}/>}{/^ca-pub-\d{16}$/.test(publisher)&&<meta name="google-adsense-account" content={publisher}/>}</Head>
}
