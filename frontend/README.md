# README - Frontend

Add the following section to your README.

---

# Frontend Setup

The frontend is built using **Next.js 15**, **TypeScript**, and **Axios**.

## Prerequisites

* Node.js **20+**
* npm **10+**

Verify your installation:

```bash
node -v

npm -v
```

---

## Navigate to frontend

```bash
cd frontend
```

---

## Install dependencies

```bash
npm install
```

---

## Configure Environment

Copy the example environment file:

```bash
cp .env.local.example .env.local
```

Edit `.env.local` if necessary.

Example:

```env
NEXT_PUBLIC_BACKEND_URL=http://localhost:8080/api/v1
```

---

## Start Development Server

```bash
npm run dev
```

Frontend will be available at:

```
http://localhost:3000
```

---

## Production Build

Build:

```bash
npm run build
```

Run:

```bash
npm run start
```

---

## Frontend Project Structure

```
frontend/
│
├── app/
│   ├── globals.css
│   ├── layout.tsx
│   └── page.tsx
│
├── components/
│   ├── HealthCard.tsx
│   ├── NameForm.tsx
│   └── NameTable.tsx
│
├── services/
│   ├── api.ts
│   ├── health.ts
│   └── name.ts
│
├── types/
│   └── name.ts
│
├── .env.local.example
├── package.json
├── next.config.ts
└── tsconfig.json
```
