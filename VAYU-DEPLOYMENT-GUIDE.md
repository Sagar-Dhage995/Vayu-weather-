# 🌤️ VAYU — India Weather App

> वायु (Vayu) means "Wind/Air" in Sanskrit & Marathi
> Real-time weather for every corner of India • Beautiful animations • PWA ready

---

## ✨ Features

- 🇮🇳 **60+ Indian cities** across all states
- 🌡️ **Real-time weather** via OpenWeatherMap API
- 📅 **7-day forecast** + hourly breakdown
- 🌧️ **Animated backgrounds** — rain, thunder, snow, stars, sun glow
- 💾 **Supabase database** — search history, favorites, weather cache
- 📱 **PWA** — installable on Android/iOS (Play Store via TWA)
- 🌐 **Fully responsive** — mobile, tablet, desktop
- 📍 **GPS location** detection
- °C / °F toggle
- ⚡ Vercel-ready deployment

---

## 🚀 DEPLOYMENT GUIDE (Step by Step)

### Step 1: Get API Keys

#### OpenWeatherMap (Free)
1. Go to https://openweathermap.org/api
2. Sign up for free account
3. Go to "API Keys" tab
4. Copy your API key (takes ~2 hours to activate)
5. Free tier: 1,000 calls/day — plenty for personal use!

#### Supabase (Free)
1. Go to https://supabase.com
2. "New Project" → choose a name & region (Singapore for India)
3. Go to **Settings → API**
4. Copy:
   - `Project URL` → `NEXT_PUBLIC_SUPABASE_URL`
   - `anon public` key → `NEXT_PUBLIC_SUPABASE_ANON_KEY`
   - `service_role` key → `SUPABASE_SERVICE_ROLE_KEY`

---

### Step 2: Setup Supabase Database

1. In Supabase Dashboard → **SQL Editor**
2. Click "New Query"
3. Paste the entire contents of `supabase-schema.sql`
4. Click **Run** ✓

This creates:
- `search_history` — tracks city searches
- `favorite_cities` — user's saved cities
- `weather_cache` — caches API responses (30 min)

---

### Step 3: Deploy to Vercel

#### Option A: GitHub (Recommended)
```bash
# 1. Create a GitHub repo and push this code
git init
git add .
git commit -m "🌤️ Initial Vayu Weather commit"
git remote add origin https://github.com/YOUR_USERNAME/vayu-weather
git push -u origin main

# 2. Go to vercel.com → "New Project" → Import your GitHub repo
# 3. Add Environment Variables (see below)
# 4. Deploy!
```

#### Option B: Vercel CLI
```bash
npm install -g vercel
vercel login
vercel --prod
```

#### Environment Variables to add in Vercel:
```
NEXT_PUBLIC_OPENWEATHER_API_KEY = your_key_here
NEXT_PUBLIC_SUPABASE_URL        = https://xxxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY   = eyJhbGci...
SUPABASE_SERVICE_ROLE_KEY       = eyJhbGci...
NEXT_PUBLIC_APP_URL             = https://your-app.vercel.app
```

---

### Step 4: Generate App Icons

For PWA icons, you need PNGs in `/public/icons/`:

**Option A: Use SVG (already included)**
The `vayu-icon.svg` is included. Use it as your base.

**Option B: Use Real Favicon Generator**
1. Go to https://realfavicongenerator.net/
2. Upload your icon (use the SVG)
3. Download the package
4. Put icons in `/public/icons/`

**Option C: If you have Node canvas installed:**
```bash
npm install canvas
node generate-icons.js
```

---

### Step 5: Make it available on Play Store

#### Method: Google Play Trusted Web Activity (TWA)

This is how you get your PWA on Play Store without building a native app!

**Tools needed:**
- Android Studio (free): https://developer.android.com/studio
- Bubblewrap CLI (Google's official tool)

**Steps:**
```bash
# 1. Install Bubblewrap
npm install -g @bubblewrap/cli

# 2. Initialize TWA project
bubblewrap init --manifest https://your-app.vercel.app/manifest.json

# It will ask you:
# - Package name: com.yourname.vayuweather
# - App name: Vayu Weather
# - Launcher name: Vayu
# - Theme color: #060b1a
# - Background color: #060b1a

# 3. Build the APK
bubblewrap build

# 4. Sign the APK (for Play Store)
# Follow: https://developer.android.com/studio/publish/app-signing
```

**Then publish to Play Store:**
1. Go to https://play.google.com/console
2. Create developer account (₹1,750 one-time fee)
3. "Create App" → Upload APK/AAB
4. Fill in store listing (screenshots, description)
5. Submit for review (~3 days)

#### Alternative: PWA Builder (Easier!)
1. Go to https://www.pwabuilder.com/
2. Enter your Vercel URL
3. It auto-generates the Android package
4. Download → upload to Play Store

---

### Step 6: Custom Domain (Optional)
1. Buy domain on GoDaddy / Namecheap
2. In Vercel → Domains → Add your domain
3. Update DNS records as shown

---

## 🛠️ Local Development

```bash
# Install dependencies
npm install

# Create .env.local file
cp .env.example .env.local
# Fill in your API keys

# Run development server
npm run dev
# Open http://localhost:3000

# Build for production
npm run build
npm start
```

---

## 📁 Project Structure

```
vayu-weather/
├── app/
│   ├── api/
│   │   ├── weather/route.ts        # OpenWeatherMap API
│   │   └── search-history/route.ts # Supabase history
│   ├── globals.css                  # Animations & design tokens
│   ├── layout.tsx                   # Root layout + PWA meta
│   └── page.tsx                     # Main page
├── components/
│   ├── AnimatedBackground.tsx       # Weather-reactive canvas bg
│   ├── CitiesGrid.tsx               # India cities browser
│   ├── HourlyForecast.tsx           # 24-hour forecast
│   ├── SearchBar.tsx                # City search + autocomplete
│   ├── WeatherHero.tsx              # Main weather card
│   └── WeeklyForecast.tsx           # 7-day forecast
├── lib/
│   ├── supabase.ts                  # DB client + helpers
│   └── weather.ts                   # Types, utils, city list
├── public/
│   ├── icons/                       # PWA icons
│   └── manifest.json                # PWA manifest
├── supabase-schema.sql              # DB setup script
├── vercel.json                      # Deployment config
└── next.config.js                   # Next.js + PWA config
```

---

## 🎨 Design Philosophy

**VAYU** uses a "cosmic India" aesthetic:
- Deep navy/indigo background — the pre-dawn sky
- Gold accents — marigold, the flower of India
- Glass morphism cards — clouds and mist
- Devanagari typography — cultural identity
- Canvas animations — living, breathing weather

---

## 📊 Supabase Tables

| Table | Purpose | Data |
|-------|---------|------|
| `search_history` | Saves every city searched | city, temp, condition |
| `favorite_cities` | User bookmarked cities | city name, coords |
| `weather_cache` | 30-min cache of API data | full weather JSON |

---

## 🆓 Free Tier Limits

| Service | Free Limit | Vayu Usage |
|---------|-----------|-----------|
| OpenWeatherMap | 1,000 calls/day | ~50 calls/day typical |
| Supabase | 500MB DB, 2GB bandwidth | Minimal |
| Vercel | 100GB bandwidth | Minimal |

All **100% free** to run until significant scale!

---

## 🙏 Credits

- Weather data: [OpenWeatherMap](https://openweathermap.org)
- Database: [Supabase](https://supabase.com)
- Hosting: [Vercel](https://vercel.com)
- Built with ❤️ for Bharat 🇮🇳

---

*वायु — the wind that carries weather across India*
