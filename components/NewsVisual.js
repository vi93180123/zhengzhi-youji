const names={TW:'台灣',US:'美國',WORLD:'國際'}
const themes=[
 ['health',/衛生|醫療|照護|長照|福利|健康|health|medicine/i,'#77bdad','公共衛生與社會福利'],
 ['money',/財政|預算|金融|利率|經濟|產業|經貿|finance|econom/i,'#d4b467','財政與經濟'],
 ['nature',/環境|氣候|能源|減碳|自然|森林|復育|災害|治水|climate/i,'#8fb879','環境與韌性'],
 ['transit',/交通|通勤|建設|運輸|鐵路|transport/i,'#86b5d9','交通與建設'],
 ['tech',/科技|數位|人工智慧|AI|tech/i,'#9da9e8','科技與數位治理'],
 ['education',/教育|世代|青年|education/i,'#d9a779','教育與世代'],
 ['defense',/國防|安全|防衛|defense/i,'#91a5bd','國防與安全'],
 ['globe',/外交|國際|移民|庇護|組織|diplomacy|world/i,'#a5b8db','國際與外交'],
 ['law',/法律|司法|法案|立法|勞動|權利|legislation|justice/i,'#c7a2d3','法律與權利'],
 ['civic',/選舉|政黨|elections/i,'#dbb779','民主制度'],
 ['civic',/.*/,'#d7b36a','公共政策']
]
function Motif({kind,color}){
 const stroke={stroke:color,strokeWidth:3,strokeLinecap:'round',strokeLinejoin:'round',fill:'none'}
 if(kind==='health')return <g {...stroke}><path d="M262 74h24V50h26v24h24v26h-24v24h-26v-24h-24z" fill={color} opacity=".72"/><rect x="224" y="30" width="150" height="119" rx="22"/><path d="M230 112h21l12-18 14 36 17-21h71" opacity=".8"/></g>
 if(kind==='money')return <g {...stroke}><path d="M212 142h178M226 142v-42h28v42m18 0V78h28v64m18 0V51h28v91m17 0V31h24v111" fill={color} fillOpacity=".17"/><path d="M220 83l53-25 36 10 60-48m-20 0h20v20"/><circle cx="230" cy="48" r="21"/><path d="M230 34v28m9-21c-20-9-23 13 0 13"/></g>
 if(kind==='nature')return <g {...stroke}><circle cx="305" cy="85" r="66"/><path d="M239 85h132m-66-66c-35 31-35 100 0 132m0-132c35 31 35 100 0 132M252 49h106M252 121h106" opacity=".45"/><path d="M270 121c4-50 43-77 92-78-6 46-37 76-78 84m-18 10 73-66" fill={color} fillOpacity=".28" strokeWidth="4"/></g>
 if(kind==='transit')return <g {...stroke}><rect x="244" y="35" width="116" height="105" rx="22" fill={color} fillOpacity=".16"/><rect x="259" y="49" width="86" height="42" rx="7"/><path d="M302 49v42M255 120h12m70 0h12M267 140l-20 22m90-22 20 22M247 162h110"/><circle cx="267" cy="112" r="6"/><circle cx="337" cy="112" r="6"/></g>
 if(kind==='tech')return <g {...stroke}><rect x="265" y="47" width="83" height="83" rx="10" fill={color} fillOpacity=".14"/><rect x="286" y="68" width="41" height="41" rx="4"/>{[0,1,2,3].map(i=><g key={i}><path d={'M'+(276+i*20)+' 47V26M'+(276+i*20)+' 130v21M265 '+(58+i*20)+'h-27M348 '+(58+i*20)+'h27'}/><circle cx={276+i*20} cy="23" r="3"/><circle cx={276+i*20} cy="155" r="3"/></g>)}</g>
 if(kind==='education')return <g {...stroke}><path d="M301 57c-23-18-49-23-82-16v94c33-7 58-2 82 16 23-18 49-23 82-16V41c-33-7-59-2-82 16z" fill={color} fillOpacity=".13"/><path d="M301 57v94m-68-93 52 14m-52 7 52 14m-52 7 52 14m31-42 52-14m-52 35 52-14m-52 35 52-14"/></g>
 if(kind==='defense')return <g {...stroke}><path d="M302 25l62 25v45c0 36-28 57-62 72-34-15-62-36-62-72V50z" fill={color} fillOpacity=".16"/><path d="M302 45l43 17v32c0 25-17 41-43 54-26-13-43-29-43-54V62z"/><path d="M281 95l15 15 31-35"/></g>
 if(kind==='globe')return <g {...stroke}><circle cx="302" cy="87" r="64"/><ellipse cx="302" cy="87" rx="31" ry="64"/><path d="M238 87h128M248 48h108M248 126h108"/><path d="M221 124c37 24 130-8 170-63" strokeWidth="7" opacity=".55"/><circle cx="376" cy="78" r="5" fill={color}/></g>
 if(kind==='law')return <g {...stroke}><path d="M302 35v105m-44 7h88M238 62h128M302 35l-14 19h28z" fill={color} fillOpacity=".16"/><path d="M250 62l-23 49h46zm104 0-23 49h46z"/><path d="M227 111c6 23 40 23 46 0m58 0c6 23 40 23 46 0" fill={color} fillOpacity=".25"/><circle cx="302" cy="62" r="8" fill={color}/></g>
 return <g {...stroke}><path d="M224 65l78-42 78 42zM234 70h136M232 140h140M218 153h168" fill={color} fillOpacity=".14"/>{[248,281,314,347].map(x=><rect key={x} x={x} y="75" width="14" height="64" rx="2" fill={color} fillOpacity=".25"/>)}<circle cx="302" cy="49" r="7"/></g>
}
export default function NewsVisual({region='TW',topic='',title=''}) {
 const [kind,rx,color,label]=themes.find(t=>t[1].test((topic||'')+' '+(title||'')))||themes[themes.length-1]
 const hash=[...(title||topic||region)].reduce((a,c)=>(a*31+c.charCodeAt(0))>>>0,17)
 return <figure className="newsVisual" aria-label={label+'示意圖'}><svg viewBox="0 0 440 180" role="img" aria-label={label+'，非事件照片'} xmlns="http://www.w3.org/2000/svg"><rect width="440" height="180" fill="#151b25"/><path d="M0 0h250L138 180H0z" fill={color} opacity=".09"/><path d="M440 0v180H318z" fill={color} opacity=".06"/>{Array.from({length:10},(_,i)=><path key={i} d={'M'+(164+i*28)+' 0v180'} stroke={color} strokeOpacity=".045"/>)}{Array.from({length:6},(_,i)=><path key={i} d={'M0 '+(i*36)+'h440'} stroke={color} strokeOpacity=".04"/>)}<circle cx={80+hash%34} cy="93" r="64" fill="none" stroke={color} opacity=".22"/><circle cx={80+hash%34} cy="93" r="48" fill="none" stroke={color} opacity=".14" strokeDasharray="4 7"/><rect x="25" y="25" width="40" height="4" rx="2" fill={color}/><text x="25" y="65" fontSize="16" fontWeight="700" fill={color} letterSpacing="2">{names[region]||'時事'}</text><text x="25" y="93" fontSize="17" fontWeight="700" fill="#eceef2">{label.length>8?label.slice(0,8):label}</text><text x="25" y="121" fontSize="10" fill="#a1acba" letterSpacing="1.8">CIVIC RECORD</text><Motif kind={kind} color={color}/><path d="M24 155h152" stroke={color} opacity=".35"/></svg><figcaption>議題示意圖</figcaption></figure>
}
