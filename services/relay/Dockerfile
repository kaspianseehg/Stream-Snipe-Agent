FROM python:3.12-slim

# Security: Run as non-root user
RUN groupadd -r ssa && useradd -r -g ssa ssa
USER ssa

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["python", "main.py"]