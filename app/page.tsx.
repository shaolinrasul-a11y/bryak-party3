'use client';

import { useEffect, useMemo, useState } from 'react';
import { supabase } from '@/lib/supabase';

type Player = { id: string; room_code: string; nickname: string; score: number; buzzed_at: string | null };
type Room = { code: string; status: string; question: string; answer: string; question_no: number; host_token: string };

const demoQuestions = [
  { question: 'Как называется столица Казахстана?', answer: 'Астана' },
  { question: 'Сколько будет 7 × 8?', answer: '56' },
  { question: 'Какой океан самый большой?', answer: 'Тихий океан' },
  { question: 'Сколько дней в високосном году?', answer: '366' }
];
const makeCode = () => Math.random().toString(36).slice(2, 6).toUpperCase();

export default function Home() {
  const [mode, setMode] = useState<'home'|'host'|'player'>('home');
  const [room, setRoom] = useState<Room | null>(null);
  const [players, setPlayers] = useState<Player[]>([]);
  const [nickname, setNickname] = useState('');
  const [roomCode, setRoomCode] = useState('');
  const [playerId, setPlayerId] = useState('');
  const [message, setMessage] = useState('');
  const [busy, setBusy] = useState(false);
  const configured = !!supabase;

  const sortedPlayers = useMemo(() => [...players].sort((a,b) => b.score-a.score || (a.buzzed_at ?? '').localeCompare(b.buzzed_at ?? '')), [players]);

  useEffect(() => {
    if (!room?.code || !supabase) return;
    const channel = supabase.channel(`room-${room.code}`)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'players', filter: `room_code=eq.${room.code}` }, () => loadPlayers(room.code))
      .on('postgres_changes', { event: '*', schema: 'public', table: 'rooms', filter: `code=eq.${room.code}` }, () => loadRoom(room.code))
      .subscribe();
    loadPlayers(room.code);
    return () => { supabase.removeChannel(channel); };
  }, [room?.code]);

  async function loadRoom(code: string) {
    if (!supabase) return;
    const { data } = await supabase.from('rooms').select('*').eq('code', code).maybeSingle();
    if (data) setRoom(data as Room);
  }
  async function loadPlayers(code: string) {
    if (!supabase) return;
    const { data } = await supabase.from('players').select('*').eq('room_code', code).order('score', { ascending: false });
    if (data) setPlayers(data as Player[]);
  }

  async function createRoom() {
    if (!supabase) return setMessage('Сначала подключим бесплатную базу Supabase — инструкция ниже.');
    setBusy(true); setMessage('');
    const code = makeCode();
    const token = crypto.randomUUID();
    const { data, error } = await supabase.from('rooms').insert({ code, status: 'lobby', question: '', answer: '', question_no: -1, host_token: token }).select().single();
    setBusy(false);
    if (error) return setMessage(error.message);
    setRoom(data as Room); setMode('host');
  }

  async function joinRoom() {
    if (!supabase) return setMessage('Сначала подключим бесплатную базу Supabase — инструкция ниже.');
    if (!nickname.trim() || !roomCode.trim()) return setMessage('Введи имя и код комнаты.');
    setBusy(true); setMessage('');
    const code = roomCode.trim().toUpperCase();
    const { data: found, error: roomError } = await supabase.from('rooms').select('*').eq('code', code).maybeSingle();
    if (roomError || !found) { setBusy(false); return setMessage('Комната не найдена. Проверь код.'); }
    const { data, error } = await supabase.from('players').insert({ room_code: code, nickname: nickname.trim(), score: 0, buzzed_at: null }).select().single();
    setBusy(false);
    if (error) return setMessage(error.message);
    setRoom(found as Room); setPlayerId(data.id); setMode('player');
  }

  async function startQuestion() {
    if (!supabase || !room) return;
    const next = (room.question_no + 1) % demoQuestions.length;
    const q = demoQuestions[next];
    const { error } = await supabase.from('rooms').update({ status: 'question', question: q.question, answer: q.answer, question_no: next }).eq('code', room.code);
    if (error) setMessage(error.message);
    await supabase.from('players').update({ buzzed_at: null }).eq('room_code', room.code);
  }

  async function buzz() {
    if (!supabase || !room || !playerId || room.status !== 'question') return;
    const { data: first } = await supabase.from('players').select('id').eq('room_code', room.code).not('buzzed_at', 'is', null).order('buzzed_at', { ascending: true }).limit(1).maybeSingle();
    if (first) return setMessage('Кто-то уже успел нажать первым!');
    const { error } = await supabase.from('players').update({ buzzed_at: new Date().toISOString() }).eq('id', playerId).is('buzzed_at', null);
    if (error) setMessage(error.message); else setMessage('Есть! Ждём ведущего.');
  }

  async function award(player: Player, points: number) {
    if (!supabase) return;
    await supabase.from('players').update({ score: player.score + points, buzzed_at: null }).eq('id', player.id);
    setMessage(`${player.nickname}: ${points > 0 ? '+1 балл' : 'без балла'}`);
  }

  return <main className="shell">
    <header className="top"><div className="brand"><span className="logo">Б!</span><span>BRYAK <b>PARTY</b></span></div><span className="pill">БЕСПЛАТНАЯ ВЕРСИЯ · MVP</span></header>
    {mode === 'home' && <section className="hero"><div className="eyebrow">ВЕЧЕРИНКА НАЧИНАЕТСЯ ЗДЕСЬ</div><h1>Кто тут<br/><em>самый умный?</em></h1><p>Один экран для всех. Телефоны вместо пультов. Победитель — один, оправдания — у остальных.</p><div className="actions"><button className="primary" disabled={busy} onClick={createRoom}>＋ Создать комнату</button><button className="secondary" onClick={() => setMode('player')}>Войти в игру →</button></div><div className="hint">Ведущий открывает игру на телевизоре, остальные заходят со смартфонов.</div></section>}
    {mode === 'player' && !room && <section className="panel narrow"><button className="back" onClick={() => setMode('home')}>← Назад</button><div className="eyebrow">ПОДКЛЮЧЕНИЕ ИГРОКА</div><h2>Залетай в игру</h2><label>Твой никнейм</label><input value={nickname} onChange={e=>setNickname(e.target.value)} placeholder="Например, Шеф-повар" maxLength={20}/><label>Код комнаты</label><input value={roomCode} onChange={e=>setRoomCode(e.target.value.toUpperCase())} placeholder="Например, A7KQ" maxLength={4}/><button className="primary full" disabled={busy} onClick={joinRoom}>Подключиться</button></section>}
    {room && mode === 'host' && <section className="game"><div className="gamebar"><span>КОМНАТА <b>{room.code}</b></span><span>{players.length} ИГРОКОВ</span></div><div className="questionbox"><div className="eyebrow">{room.status === 'lobby' ? 'ЖДЁМ ИГРОКОВ' : `ВОПРОС ${room.question_no+1}`}</div><h2>{room.status === 'lobby' ? 'Собираем команду!' : room.question}</h2><p>{room.status === 'lobby' ? 'Пусть друзья отсканируют QR-код или введут код комнаты.' : 'Кто первым знает ответ — жми кнопку на телефоне!'}</p><button className="primary" onClick={startQuestion}>{room.status === 'lobby' ? 'Начать игру →' : 'Следующий вопрос →'}</button></div><div className="scoreboard"><h3>ТАБЛИЦА ЛИДЕРОВ</h3>{sortedPlayers.length ? sortedPlayers.map((p,i)=><div className="scoreline" key={p.id}><span><b className="rank">{i+1}</b>{p.nickname}</span><b>{p.score}</b></div>) : <div className="empty">Пока никого. Неужели ты один пришёл? 😅</div>}</div>{room.status === 'question' && <div className="answerbox"><div className="eyebrow">ПЕРВЫМ НАЖАЛИ</div>{sortedPlayers.filter(p=>p.buzzed_at).map(p=><div className="scoreline" key={p.id}><span>{p.nickname}</span><span className="award"><button onClick={()=>award(p,1)}>Верно +1</button><button className="secondary small" onClick={()=>award(p,0)}>Мимо</button></span></div>)}</div>}</section>}
    {room && mode === 'player' && <section className="panel playerpanel"><div className="eyebrow">КОМНАТА {room.code}</div><h2>Ты в игре, {nickname}!</h2>{room.status === 'question' ? <><div className="playerquestion">{room.question}</div><button className="buzz" onClick={buzz}>ЖМАК!</button></> : <div className="waiting">Ждём вопрос от ведущего…<span>👀</span></div>}<div className="myrank">Твой счёт: {players.find(p=>p.id===playerId)?.score ?? 0}</div></section>}
    {message && <div className="toast">{message}</div>}
    {!configured && mode === 'home' && <section className="setup"><h3>Чтобы оживить игру, подключим бесплатную базу</h3><p>Нужен один бесплатный проект Supabase. Это займёт несколько минут. Инструкция и SQL уже подготовлены в архиве проекта.</p></section>}
    <footer>BRYAK PARTY <span>·</span> Сделано для шумных компаний</footer>
  </main>;
}
