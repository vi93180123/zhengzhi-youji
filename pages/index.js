import { useEffect, useState } from 'react'
import { supabase, hasConfig } from '../lib/supabaseClient'

export default function Home() {
  const [politicians, setPoliticians] = useState([])
  const [events, setEvents] = useState([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  useEffect(() => {
    async function load() {
      if (!hasConfig || !supabase) { setLoading(false); return }
      const { data: pol, error: e1 } = await supabase.from('politicians').select('*').order('id')
      if (e1) { setError('資料庫連不到 politicians 表：' + e1.message); setLoading(false); return }
      setPoliticians(pol || [])
      const { data: ev } = await supabase.from('events').select('*').order('created_at', { ascending: false }).limit(20)
      setEvents(ev || [])
      setLoading(false)
    }
    load()
  }, [])
  return (
    <div className="wrap">
      <header className="header">
        <div className="logo">政治有跡</div>
        <div className="sub">全台灣政治人物公開紀錄查核 · 同一套標準查所有政黨與無黨籍</div>
      </header>
      <div className="card">
        <h2>資料庫連線狀態</h2>
        {!hasConfig && <p className="warn">還沒設定 Vercel 環境變數。請到 Vercel 設定加入 NEXT_PUBLIC_SUPABASE_URL 和 NEXT_PUBLIC_SUPABASE_ANON_KEY，再按重新部署。</p>}
        {hasConfig && loading && <p>連線中…</p>}
        {hasConfig && !loading && !error && <p className="ok">已連到你的 Supabase 資料庫。politicians 有 {politicians.length} 筆，events 有 {events.length} 筆。</p>}
        {error && <p className="warn">{error}</p>}
        <p className="small">這裡只顯示真實資料庫的資料，不會自己編假人物。沒有資料時會顯示尚無資料，不造假。</p>
      </div>
      <h2>22 縣市首長</h2>
      {loading ? <p>載入中…</p> : politicians.length === 0 ? (
        <div className="empty"><p>尚無資料。</p><p className="small">下一步我們會從官方公開資料匯入 22 位縣市首長，每一筆都會標來源。現在這是空的，是正常的。</p></div>
      ) : (
        <div className="grid">
          {politicians.map(p => (
            <div key={p.id} className="person"><div className="name">{p.name}</div><div>{p.title} · {p.county_city || ''}</div><div className="small">{p.party || '政黨未填'} · {p.status || ''}</div></div>
          ))}
        </div>
      )}
      <h2>最新查證事件</h2>
      {events.length === 0 ? <p className="small">尚無查證事件。事件只會在有證據、有來源、人工審核後才會公開。</p> : events.map(e => (
        <div key={e.id} className="event"><b>{e.title}</b><div className="small">狀態：{e.verification_status} · 分類：{e.category || '未分類'}</div><p>{e.description}</p>{e.evidence_url && <a href={e.evidence_url} target="_blank" rel="noreferrer">看原始證據</a>}</div>
      ))}
      <div className="card">
        <h2>使用原則</h2>
        <ul>
          <li>不評分政治人物本人，只評事件和證據。</li>
          <li>沒證據的爆料不公開。司法案件要分偵查、起訴、審理、有罪確定、無罪、不起訴。</li>
          <li>基本政治資訊與查證結果永久免費。付費刪記錄、付費改記錄、政治人物政黨廣告，一律不收。</li>
        </ul>
      </div>
      <footer>政治有跡 · 資料來自公開來源，公開前會人工查核原始來源。正式上線前需經法律審查。</footer>
    </div>
  )
}
