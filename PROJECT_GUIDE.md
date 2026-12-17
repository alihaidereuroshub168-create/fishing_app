# Kasani Fish — Project Guide (Roman Urdu)

Ye file poore project ka khulasa deti hai: app kaise kaam karti hai, kaun si
technologies use hui hain, har feature kaise chalta hai, aur is ke kya fayde hain.

---

## 1. Project kya hai

Kasani Fish ek mobile app hai jo seafood (fish aur seafood products) order karne
ke liye bani hai. User login karta hai, products dekh sakta hai, search aur
filter kar sakta hai, cart mein add karta hai, delivery ka din / market / time
slot chunta hai, aur order place karta hai. User apne purane orders dekh sakta
hai, favorites rakh sakta hai, aur apni profile edit kar sakta hai.

App English aur French dono mein chalti hai.

---

## 2. System kaise kaam karta hai

Project 3 hisson se bana hai:

1. **Mobile app (Flutter / Dart)**
   Phone par chalti hai. Screens dikhati hai aur backend ko HTTP requests bhejti hai.

2. **Backend API (Node.js + Express)**
   App ki requests leta hai, check karta hai (validation + login token),
   logic chalata hai, aur database se data laata / save karta hai.

3. **Database (Neon Postgres — cloud)**
   Users, products, locals (markets), time slots, favorites, orders aur
   order items save karta hai.

### Data ka flow

```
Phone (Flutter app)
   |  HTTP request + Accept-Language + Authorization: Bearer <token>
   v
Backend API (Node.js + Express, port 3000)
   |  SQL query (pg)
   v
Neon Postgres (cloud database)
   |
   v
Jawab JSON -> App -> Screen par dikhta hai
```

- App ka default server address `http://localhost:3000` hai.
- Phone USB se juda hai aur `adb reverse tcp:3000 tcp:3000` chalta hai,
  is liye phone ka `localhost:3000` is PC ke backend ko milta hai.
- Doosre server ke liye app mein `API_BASE_URL` set kar sakte hain:
  `flutter run --dart-define=API_BASE_URL=http://<address>:3000`

---

## 3. Technologies aur unka kaam

### App (Flutter)

| Technology | Kaam |
|---|---|
| Flutter / Dart | UI aur app ka logic |
| Riverpod (`flutter_riverpod`) | State manage karna (login session, cart, favorites, orders) |
| `http` | Backend se API calls |
| `shared_preferences` | Phone par login token save karna |
| Material UI | Buttons, cards, colors, theme |
| `L10n` (apni class) | App ke words English / French mein |
| Inter font | App ka text font |

### Backend (Node.js)

| Technology | Kaam |
|---|---|
| Node.js 26 + Express 5 | API server aur routes |
| `pg` | Neon Postgres se connection |
| `bcryptjs` | Password ko hash karna (plain password save nahi hota) |
| `jsonwebtoken` | Login token (JWT) banana aur check karna — 7 din valid |
| `cors` | App ko API call karne ki ijazat |
| `i18n.js` (apna code) | `Accept-Language` header se jawab EN / FR mein |

### Database

| Cheez | Kaam |
|---|---|
| Neon Postgres (free cloud) | Saara data cloud par save |
| Tables | `users`, `products`, `locals`, `time_slots`, `favorites`, `orders`, `order_items`, `password_resets` |

---

## 4. Folder structure (kahan kya hai)

```
kasani_fish/
├── lib/                        # Flutter app ka code
│   ├── main.dart               # App ka start, routes
│   ├── core/
│   │   ├── app_colors.dart     # Colors
│   │   ├── app_routes.dart     # Route names
│   │   ├── app_theme.dart      # Theme
│   │   └── l10n.dart           # English / French words
│   ├── data/
│   │   ├── api/api_client.dart # HTTP client (token + language header)
│   │   ├── models/             # Product, User, Order, Local, etc.
│   │   ├── repositories/       # Products aur delivery data
│   │   └── mock/               # Purana mock data
│   ├── features/
│   │   ├── auth/               # Splash, Welcome, Login, Register, Forgot password, session
│   │   ├── home/               # Home screen, bottom tabs
│   │   ├── cart/               # Cart aur order place
│   │   ├── historial/          # Orders history
│   │   ├── favoritos/          # Favorites
│   │   └── perfil/             # Profile + language + logout
│   └── widgets/                # Bottom nav, product row, stepper, language toggle, etc.
├── backend/                    # Node.js backend
│   ├── package.json
│   └── src/
│       ├── server.js           # Express app, routes, /api/health
│       ├── db.js               # Postgres pool, tables, seed, migration
│       ├── seed.js             # Products, locals, time slots ka data
│       ├── i18n.js             # EN / FR helper
│       ├── auth-config.js      # JWT secret + expiry
│       ├── middleware/auth.js  # Token check
│       └── routes/             # auth, products, delivery, favorites, profile, orders
├── android/ ios/ linux/ macos/ windows/ web/   # Platform folders
├── assets/                     # Images aur fonts
├── .env.local                  # Neon database keys (git par nahi jata)
├── .neon                       # Neon project info (git par nahi jata)
└── PROJECT_GUIDE.md            # Ye file
```

---

## 5. Features (aur wo kaise kaam karte hain)

### 5.1 Splash, Welcome, Login, Register

- **Splash screen** start par khulti hai. Phone par saved token check karti hai
  (`GET /api/auth/me`). Token sahi ho to user seedha Home par jata hai,
  warna Welcome / Login par.
- **Register:** user naam, email, password, restaurant ka naam aur address
  deta hai. Backend sab fields check karta hai, email valid hai ya nahi,
  password kam se kam 6 characters, aur email pehle se registered to nahi.
  Password `bcrypt` se hash hota hai. User DB mein save hota hai aur naye user
  ko kuch default favorites milte hain.
- **Login:** backend email se user dhoondta hai, password hash compare karta hai,
  phir JWT token deta hai. App token ko phone par save karti hai.
- **Har protected request** mein token `Authorization: Bearer <token>` header
  se jata hai. Backend token check karta hai aur user ki ID nikalta hai.

### 5.2 Home screen (products, search, filters)

- Products backend se aate hain (`GET /api/products`).
- **Search:** user kuch type kare to app `?search=...` bhejti hai.
- **Filters:** Fresh / Frozen aur Fish / Seafood chips server par filter karte hain.
- **Quantity stepper:** har product par `+` / `-` se quantity set hoti hai
  aur cart mein add hoti hai.
- **Heart icon:** product ko favorites mein add / remove karta hai.

### 5.3 Cart aur order place

- Cart mein added products, unki quantity aur note (comment) hota hai.
- Delivery details API se aati hain:
  - **Locals (markets):** `GET /api/locals`
  - **Time slots:** `GET /api/time-slots`
- User din (aaj / kal), market aur time slot chunta hai.
- **Place order:** `POST /api/orders` order aur uske items DB mein save karta hai
  aur order number deta hai (jaise `KF-1008`).

### 5.4 Historial (orders history)

- `GET /api/orders` logged-in user ke orders laata hai.
- Har order mein items, quantities, total, delivery details aur status hota hai.
- Order ki detail `GET /api/orders/:id` se aati hai.

### 5.5 Favoritos (favorites)

- `GET /api/favorites` user ke favorites laata hai.
- `POST /api/favorites` product add karta hai.
- `DELETE /api/favorites/:productId` product hataata hai.
- Favorites har user ke liye alag save hote hain.

### 5.6 Perfil (profile)

- `GET /api/profile` user ki info laata hai.
- `PUT /api/profile` naam, email, restaurant ka naam aur address update karta hai.
- **Language card:** English / French toggle.
- **Logout:** token phone se aur memory se hataata hai.

### 5.7 Forgot / Reset password

- `POST /api/auth/forgot-password` email par 6-digit code banata hai.
- `POST /api/auth/reset-password` email + code + naya password se password
  badal deta hai.
- Abhi **dev mode** mein code response / screen par dikhta hai. Production mein
  ise email se bhejna hoga (jaise email service se).

### 5.8 Language (English / French)

- App ke words `lib/core/l10n.dart` se aate hain (`languageProvider` EN/FR rakhta hai).
- App har request mein `Accept-Language: en` ya `fr` bhejti hai.
- Backend product names (`name_en` / `name_fr`), local names, aur error messages
  isi language mein deta hai.
- Is liye sirf UI nahi, API ka data bhi translate hota hai.

---

## 6. API endpoints (backend)

Base URL: `http://localhost:3000`

| Method | Endpoint | Kaam | Login chahiye? |
|---|---|---|---|
| GET | `/api/health` | Server aur database check, counts | Nahi |
| POST | `/api/auth/register` | Naya account | Nahi |
| POST | `/api/auth/login` | Login + token | Nahi |
| GET | `/api/auth/me` | Current user | Haan |
| POST | `/api/auth/forgot-password` | Reset code maangna | Nahi |
| POST | `/api/auth/reset-password` | Naya password set karna | Nahi |
| GET | `/api/products` | Products list, `search`, `category`, `type` filters | Nahi |
| GET | `/api/products/:id` | Ek product | Nahi |
| GET | `/api/locals` | Markets list | Nahi |
| GET | `/api/time-slots` | Delivery time slots | Nahi |
| GET | `/api/favorites` | User ke favorites | Haan |
| POST | `/api/favorites` | Favorite add | Haan |
| DELETE | `/api/favorites/:productId` | Favorite remove | Haan |
| GET | `/api/profile` | Profile info | Haan |
| PUT | `/api/profile` | Profile update | Haan |
| GET | `/api/orders` | User ke orders | Haan |
| GET | `/api/orders/:id` | Ek order | Haan |
| POST | `/api/orders` | Naya order | Haan |

Errors bhi English / French mein aate hain, `Accept-Language` ke hisaab se.

---

## 7. Database tables (khulasa)

| Table | Kya rakhta hai |
|---|---|
| `users` | Naam, email, password hash, restaurant, address, role, created_at |
| `products` | Naam EN/FR, price, category (fresh/frozen), type (fish/seafood), image |
| `locals` | Markets ke naam EN/FR |
| `time_slots` | Delivery ke time slots |
| `favorites` | Kaun sa user kaun sa product favorite rakhta hai |
| `orders` | Order number, user, total, status, delivery din, local, slot, comment |
| `order_items` | Har order ke products, quantity, price |
| `password_resets` | Reset codes aur unki expiry |

Backend start hone par `initDb()` tables banata hai (agar pehle se na hon),
aur zaroorat ho to seed data daalta hai.

---

## 8. Security

- Password kabhi plain save nahi hota — sirf `bcrypt` hash.
- Login ke baad JWT token milta hai (7 din valid).
- Protected routes `requireAuth` middleware se token check karte hain.
- Har user sirf apna profile, favorites aur orders dekh / badal sakta hai.
- Neon database keys `.env.local` mein hain, aur `.env.local` + `.neon`
  `.gitignore` mein hain — ye GitHub par nahi jate.
- SQL queries `$1, $2` parameters se banti hain (SQL injection se bachao).

---

## 9. Project kaise chalayein (Windows + Git Bash)

### Backend start karna

```bash
cd kasani_fish/backend
node src/server.js
```

Server `http://localhost:3000` par chalta hai. Check karne ke liye:

```bash
curl http://localhost:3000/api/health
```

`.env.local` project root (`kasani_fish/`) se load hota hai. Us mein
`DATABASE_URL` (Neon connection string) hona chahiye.

### Phone par app chalana

1. Phone USB se connect karein aur USB debugging on ho.
2. Port forward karein:
   ```bash
   adb -s <device-id> reverse tcp:3000 tcp:3000
   ```
3. APK build karein:
   ```bash
   flutter build apk --debug
   ```
4. Install karein:
   ```bash
   adb -s <device-id> install -r build/app/outputs/flutter-apk/app-debug.apk
   ```

### Test accounts (demo)

| Email | Password |
|---|---|
| `carlos@elpuerto.pe` | `123456` |
| `ali@test.com` | `123456` |
| `pgtest@test.com` | `123456` |

---

## 10. Is ka fayda kya hai

- **Data cloud par safe:** phone khoye ya badle, account aur orders Neon mein
  mehfooz rehte hain.
- **Har user ka data alag:** JWT token se backend pehchanta hai ke request
  kis user ki hai.
- **Passwords safe:** hash form mein save hote hain.
- **Ek backend, bohat users:** aik hi server sab phones ko serve kar sakta hai.
- **Do zubanein:** English aur French — UI aur API data dono translate hote hain.
- **Data foran update:** products, prices, markets ya time slots database mein
  badlein, app mein foran nazar aate hain (naya app build karne ki zaroorat nahi).
- **Free database:** Neon ka free plan shuru ke liye kaafi hai.
- **Aasan structure:** app, backend aur database alag hain — kisi ko badalna
  doosron ko tode baghair aasan hai.

---

## 11. Abhi ki limits aur agla qadam

1. **Backend abhi local PC par chalta hai.** Phone sirf USB + `adb reverse` se
   judta hai. Bina PC / bina USB chalane ke liye backend ko cloud par deploy
   karein (jaise Render free plan) aur app mein `API_BASE_URL` us address par
   set karein.
2. **Reset code email se nahi jata.** Abhi dev mode mein response / screen par
   aata hai. Production mein email service (jaise SMTP ya email API) lagani hogi.
3. **App abhi debug APK hai.** Play Store par dene ke liye release build,
   app icon aur signing key chahiye.
4. **Test data:** `pgtest@test.com` aur test order `KF-1008` database mein hain.
   Zaroorat ho to hata sakte hain.
5. **Legacy SQLite file** `backend/data/kasani.db` ab use nahi hoti.

---

## 12. Ahem commands (quick reference)

```bash
# Backend chalana (root se)
cd kasani_fish/backend && node src/server.js

# Backend band karna (port 3000)
netstat -ano | grep ":3000" | grep LISTEN | awk '{print $NF}' | head -1
taskkill //F //PID <pid>

# Flutter analyze
cd kasani_fish && flutter analyze

# Debug APK banana
flutter build apk --debug

# Phone port forward
adb -s <device-id> reverse tcp:3000 tcp:3000

# GitHub par push (agar changes hon)
git add . && git commit -m "message" && git push
```
