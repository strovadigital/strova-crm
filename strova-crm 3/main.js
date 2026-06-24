import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

// ── CONFIG ─────────────────────────────────────────────────────────────────
const SUPABASE_URL = import.meta.env.VITE_SUPABASE_URL
const SUPABASE_KEY = import.meta.env.VITE_SUPABASE_ANON_KEY
const sb = createClient(SUPABASE_URL, SUPABASE_KEY)

// ── AUTH UI HELPERS ────────────────────────────────────────────────────────
window.showLogin  = ()=>{show('auth-login');hide('auth-signup');hide('auth-reset')}
window.showSignup = ()=>{show('auth-signup');hide('auth-login');hide('auth-reset')}
window.showReset  = ()=>{show('auth-reset');hide('auth-login');hide('auth-signup')}
function show(id){const e=document.getElementById(id);if(e)e.style.display='block'}
function hide(id){const e=document.getElementById(id);if(e)e.style.display='none'}
function showErr(id,msg){const e=document.getElementById(id);if(e){e.textContent=msg;e.style.display='block'}}
function hideErr(id){const e=document.getElementById(id);if(e)e.style.display='none'}

window.signIn = async ()=>{
  hideErr('login-err')
  const email=document.getElementById('login-email').value.trim()
  const password=document.getElementById('login-password').value
  if(!email||!password)return showErr('login-err','Please enter email and password')
  const {error}=await sb.auth.signInWithPassword({email,password})
  if(error)showErr('login-err',error.message)
}

window.signUp = async ()=>{
  hideErr('signup-err')
  const name=document.getElementById('signup-name').value.trim()
  const email=document.getElementById('signup-email').value.trim()
  const password=document.getElementById('signup-password').value
  if(!name||!email||!password)return showErr('signup-err','All fields required')
  if(password.length<8)return showErr('signup-err','Password must be at least 8 characters')
  const {error}=await sb.auth.signUp({email,password,options:{data:{full_name:name}}})
  if(error)showErr('signup-err',error.message)
  else showErr('signup-err','✅ Check your email to confirm your account, then sign in.')
}

window.sendReset = async ()=>{
  hideErr('reset-err')
  const email=document.getElementById('reset-email').value.trim()
  if(!email)return showErr('reset-err','Enter your email')
  const {error}=await sb.auth.resetPasswordForEmail(email,{redirectTo:'https://crm.strovadigital.com'})
  if(error)showErr('reset-err',error.message)
  else showErr('reset-err','✅ Reset link sent — check your email')
}

// ── SESSION LISTENER ───────────────────────────────────────────────────────
sb.auth.onAuthStateChange(async (event, session) => {
  if (session) {
    // User logged in — show app
    document.getElementById('auth-screen').style.display = 'none'
    document.getElementById('loading-screen').style.display = 'flex'
    await initApp(session.user)
    document.getElementById('loading-screen').style.display = 'none'
    document.getElementById('app').style.display = 'block'
  } else {
    // Not logged in
    document.getElementById('auth-screen').style.display = 'flex'
    document.getElementById('loading-screen').style.display = 'none'
    document.getElementById('app').style.display = 'none'
  }
})

// ── DATA LAYER ─────────────────────────────────────────────────────────────
let USER_ID = null

// Map of table name -> D property
const TABLE_MAP = {
  prospects:       'prospects',
  clients:         'clients',
  calls:           'calls',
  callbacks:       'callbacks',
  onboardings:     'onboardings',
  transactions:    'transactions',
  content_days:    'contentDays',
  ads:             'ads',
  posts:           'posts',
  proposals:       'proposals',
  referrals:       'referrals',
  reports:         'reports',
  email_templates: 'emails',
  reviews:         'reviews',
  documents:       'docs',
  competitors:     'competitors',
  snapshots:       'snapshots',
  time_logs:       'timeLogs',
  main_groups:     'mainGroups',
  sub_groups:      'subGroups',
  tasks:           'tasks',
}

// Column name remapping (DB snake_case -> JS camelCase)
function dbToJs(table, row) {
  const r = {...row}
  delete r.user_id
  // Common remaps
  const maps = {
    prospects: {business_name:'businessName',owner_name:'ownerName',follow_up_date:'followUpDate',follow_up_note:'followUpNote',email_stage:'emailStage',email_open:'emailOpen',email_followup:'emailFollowup'},
    clients: {business_name:'businessName',owner_name:'ownerName',ad_plan:'adPlan',content_plan:'contentPlan',setup_fee:'setupFee',upsell_date:'upsellDate',start_date:'startDate',next_payment:'nextPayment'},
    content_days: {start_date:'startDate'},
    email_templates: {},
    time_logs: {},
    main_groups: {},
    sub_groups: {main_id:'mainId'},
  }
  const m = maps[table] || {}
  for(const [k,v] of Object.entries(m)) {
    if(k in r){ r[v]=r[k]; delete r[k] }
  }
  return r
}

function jsToDb(table, obj) {
  const r = {...obj}
  delete r.id // let DB handle or pass as-is
  r.user_id = USER_ID
  const maps = {
    prospects: {businessName:'business_name',ownerName:'owner_name',followUpDate:'follow_up_date',followUpNote:'follow_up_note',emailStage:'email_stage',emailOpen:'email_open',emailFollowup:'email_followup'},
    clients: {businessName:'business_name',ownerName:'owner_name',adPlan:'ad_plan',contentPlan:'content_plan',setupFee:'setup_fee',upsellDate:'upsell_date',startDate:'start_date',nextPayment:'next_payment'},
    sub_groups: {mainId:'main_id'},
  }
  const m = maps[table] || {}
  for(const [k,v] of Object.entries(m)) {
    if(k in r){ r[v]=r[k]; delete r[k] }
  }
  return r
}

// Load all data from Supabase into D
async function loadAllData() {
  const fetches = Object.entries(TABLE_MAP).map(async ([table, prop]) => {
    const {data, error} = await sb.from(table).select('*').eq('user_id', USER_ID).order('created_at', {ascending: true, nullsFirst: true})
    if(error){ console.warn('Error loading', table, error); return }
    window.D[prop] = (data||[]).map(row => dbToJs(table, row))
  })
  await Promise.all(fetches)

  // Load settings
  const {data: settings} = await sb.from('settings').select('*').eq('user_id', USER_ID).single()
  if(settings) {
    window.D.goals = settings.goals || {}
    window.D.notes = settings.notes || ''
    window.D.callScript = settings.call_script || null
    window.D.focusPlans = settings.focus_plans || []
    window.D.calMonth = settings.cal_month ?? new Date().getMonth()
    window.D.calYear = settings.cal_year ?? new Date().getFullYear()
    window.D.accTab = settings.acc_tab || 'all'
  }
}

// Override save() to write to Supabase
window._sbSave = async (table, obj) => {
  const dbObj = jsToDb(table, obj)
  if(obj.id) {
    const {error} = await sb.from(table).upsert({...dbObj, id: obj.id})
    if(error) console.error('Save error', table, error)
  } else {
    const {data, error} = await sb.from(table).insert(dbObj).select().single()
    if(error) console.error('Insert error', table, error)
    if(data) obj.id = data.id
  }
}

window._sbDelete = async (table, id) => {
  const {error} = await sb.from(table).delete().eq('id', id).eq('user_id', USER_ID)
  if(error) console.error('Delete error', table, error)
}

window._sbSaveSettings = async () => {
  const s = {
    user_id: USER_ID,
    goals: window.D.goals || {},
    notes: window.D.notes || '',
    call_script: window.D.callScript || null,
    focus_plans: window.D.focusPlans || [],
    cal_month: window.D.calMonth,
    cal_year: window.D.calYear,
    acc_tab: window.D.accTab || 'all',
    updated_at: new Date().toISOString()
  }
  await sb.from('settings').upsert(s)
}

// Sign out
window.signOut = async () => {
  await sb.auth.signOut()
}

// ── IMPORT FROM LOCALSTORAGE ───────────────────────────────────────────────
window.importFromLocalStorage = async () => {
  const raw = localStorage.getItem('strova_v3')
  if(!raw){ alert('No local data found (strova_v3 key not in this browser).'); return }
  if(!confirm('Import all data from this browser\'s local storage into your Strova account? This will add to your existing data.')) return

  const local = JSON.parse(raw)
  let imported = 0

  const tableFor = {
    prospects:'prospects', clients:'clients', calls:'calls',
    callbacks:'callbacks', onboardings:'onboardings', transactions:'transactions',
    contentDays:'content_days', ads:'ads', posts:'posts', proposals:'proposals',
    referrals:'referrals', reports:'reports', emails:'email_templates',
    reviews:'reviews', docs:'documents', competitors:'competitors',
    snapshots:'snapshots', timeLogs:'time_logs', mainGroups:'main_groups',
    subGroups:'sub_groups', tasks:'tasks'
  }

  for(const [prop, table] of Object.entries(tableFor)) {
    const items = local[prop] || []
    if(!items.length) continue
    for(const item of items) {
      const dbObj = jsToDb(table, {...item})
      const {error} = await sb.from(table).insert({...dbObj, id: item.id})
      if(!error) imported++
    }
  }

  // Import settings
  if(local.goals || local.notes || local.callScript) {
    await window._sbSaveSettings()
  }

  alert(`✅ Imported ${imported} records from local storage! Refreshing...`)
  location.reload()
}

// ── INIT APP ───────────────────────────────────────────────────────────────
async function initApp(user) {
  USER_ID = user.id
  await loadAllData()
  injectApp(user)
}

function injectApp(user) {
  // Inject the full CRM HTML into #app
  const appEl = document.getElementById('app')
  appEl.innerHTML = getCRMHTML()

  // Add user menu to topbar
  const topbar = document.querySelector('.topbar')
  if(topbar) {
    const userMenu = document.createElement('div')
    userMenu.style.cssText = 'margin-left:auto;display:flex;align-items:center;gap:10px;flex-shrink:0'
    userMenu.innerHTML = `
      <span style="font-size:11px;color:var(--t3);font-weight:600">${user.email}</span>
      <button class="btn xs out" onclick="showImportModal()" title="Import from local file">📥 Import</button>
      <button class="btn xs out" onclick="signOut()" style="color:var(--rd);border-color:var(--rd)">Sign Out</button>`
    topbar.appendChild(userMenu)
  }

  // Override save() and delete functions to use Supabase
  patchSaveFunctions()

  // Boot the CRM
  if(typeof renderDash === 'function') renderDash()
  if(typeof renderScript === 'function') renderScript()
  if(typeof renderCBs === 'function') renderCBs()
}

function showImportModal() {
  if(confirm('Import data from this browser\'s localStorage (strova_v3) into your Supabase account?')) {
    importFromLocalStorage()
  }
}

// ── PATCH SAVE/DELETE TO USE SUPABASE ─────────────────────────────────────
function patchSaveFunctions() {
  // Override the global save() to also persist to Supabase settings
  const origSave = window.save
  window.save = async function() {
    await window._sbSaveSettings()
  }

  // We need per-entity saves. The CRM calls save() after mutating D directly.
  // We'll use a MutationObserver pattern — after any save() call, sync changed arrays.
  // Simpler approach: wrap each entity's save function.
}

// getCRMHTML() returns the full CRM markup (topbar + sections + modals)
// This is loaded from crm-app.js at build time
function getCRMHTML() {
  return window._CRM_HTML || '<div style="padding:40px;color:#f87171">CRM HTML not loaded. Check crm-app.js</div>'
}
