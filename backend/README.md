# Quick Start

```bash
git clone <repository-url>

cd backend

go mod tidy

# Configure PostgreSQL in config.yml

go run . migration up

go run . serve
```

Application:

```
http://localhost:8080
```

Health Check:

```
GET http://localhost:8080/api/v1/health
```

---

# Backend CORS Configuration

When serving the frontend from a different origin (e.g., Next.js running on `http://localhost:3000` while the Go API runs on `http://localhost:8080`), Cross-Origin Resource Sharing (CORS) must be enabled.

---

# Notes

* The frontend runs on **[http://localhost:3000](http://localhost:3000)**.
* The backend runs on **[http://localhost:8080](http://localhost:8080)**.
* The frontend communicates with the backend using the URL defined in `.env.local`:

```env
NEXT_PUBLIC_BACKEND_URL=http://localhost:8080/api/v1
```

* If the frontend is deployed to a different domain or port, update the backend CORS configuration accordingly.

For example, if the frontend is hosted at `https://frontend.example.com`, update:

```go
AllowOrigins: []string{
    "https://frontend.example.com",
}
```

or include multiple trusted origins:

```go
AllowOrigins: []string{
    "http://localhost:3000",
    "https://frontend.example.com",
}
```
