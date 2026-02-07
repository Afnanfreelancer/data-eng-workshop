Here is a professional, comprehensive `README.md` file for your project.

It documents **what** you built, **how** to run it, and most importantly, **why** we made specific technical choices (like `uv`, Docker Networks, and Volumes). You can copy this directly into your VS Code.

---

```markdown
 Data Engineering Workshop: Docker, Postgres & Data Ingestion

 📖 Overview
This project demonstrates a fundamental data engineering pipeline built with modern tools. It automates the process of:
1.  Downloading NY Taxi data (CSV) from the web.
2.  Processing the data using Python (Pandas).
3.  Ingesting  the clean data into a PostgreSQL database.

The entire infrastructure (Database, GUI, and Ingestion Script) is containerized using **Docker** and orchestrated with Docker Compose, ensuring reproducibility across any environment.

---

## 🛠 Prerequisites
* OS: Windows 10/11 with **WSL2 (Ubuntu)**.
* Docker: Docker Desktop (WSL2 Integration enabled).
* Python Tooling: `uv` (An extremely fast Python package manager written in Rust).

---

## 📂 Project Structure
```text
data-eng-workshop/
├── .venv/                  # Local virtual environment (managed by uv)
├── Dockerfile              # The "Recipe" for building our Python ingestion image
├── docker-compose.yaml     # Defines our Infrastructure (Postgres + pgAdmin)
├── ingest_data.py          # The main ETL script (Extract, Transform, Load)
├── pyproject.toml          # The "ID Card" for our project (dependencies & version)
└── README.md               # Project documentation

```

---

## 🚀 Phase 1: Environment Setup

We use `uv` instead of standard `pip` because it is faster and uses a strict lockfile to prevent "dependency hell."

**1. Initialize the Project:**

```bash
# Navigate to D: drive (Best practice for space management)
cd /mnt/d/projects/data-eng-workshop

# Initialize uv with Python 3.12
uv init --python=3.12

# Install required Data Engineering libraries
uv add pandas sqlalchemy psycopg2-binary click

```

---

## 🐳 Phase 2: Containerization

We package our Python script into a Docker Image. This solves the *"It works on my machine"* problem.

**1. Build the Image:**

```bash
docker build -t taxi_ingest:v001 .

```

**Key Concepts in `Dockerfile`:**

* **Base Image:** `python:3.12-slim` (Keeps the image small).
* **Layer Caching:** We copy `uv.lock` before the code so Docker doesn't re-install libraries every time we change a line of code.
* **Entrypoint:** The container is configured to automatically run `ingest_data.py` on startup.

---

## 🏗 Phase 3: Infrastructure (Docker Compose)

Instead of running long, manual `docker run` commands, we use **Docker Compose** to define our infrastructure as code.

**1. Start the Services:**

```bash
docker compose up -d

```

**What this starts:**

* **PostgreSQL (`pgdatabase`):** Running on port `5432`.
* **pgAdmin (`pgadmin`):** A web GUI running on port `8085`.
* **Network:** Automatically creates `data-eng-workshop_default` so containers can talk to each other.
* **Volumes:** Persists data in `ny_taxi_postgres_data` so we don't lose rows when containers restart.

**2. Access pgAdmin:**

* URL: `http://localhost:8085`
* Login: `admin@admin.com` / `root`
* **Server Connection:** Hostname must be `pgdatabase` (Not localhost!).

---

## 🔄 Phase 4: Running the Ingestion

We run our ingestion container *ephemerally* (it runs once, does the job, and exits).

**Run the Pipeline:**

```bash
docker run -it \
  --network=data-eng-workshop_default \
  taxi_ingest:v001 \
    --pg-user=root \
    --pg-pass=root \
    --pg-host=pgdatabase \
    --pg-port=5432 \
    --pg-db=ny_taxi \
    --target-table=yellow_taxi_trips_2021_01 \
    --year=2021 \
    --month=1

```

**Why these flags?**

* `--network`: Connects the ingestion container to the database network.
* `--pg-host=pgdatabase`: Uses the **Service Name** defined in Docker Compose.

---

## 🧠 Key Lessons Learned

1. **User Permissions:** Always work as the standard user (`wsl`) in `/mnt/d/projects/`. Avoid running `mkdir` or `code .` as `root` to prevent permission lockouts.
2. **Networking:** `localhost` inside a container refers to the container itself. To talk to other containers, we must use **Docker Networks** and address them by their **Service Name**.
3. **Volumes:** Containers are temporary. We use Named Volumes to make sure our Database storage survives even if the container is deleted.

```

```