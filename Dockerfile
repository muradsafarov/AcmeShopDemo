FROM python:3.11-slim

WORKDIR /app

# Install dependencies first (Docker layer caching)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of the application
COPY . .

# Hugging Face Spaces expects the application on port 7860
ENV ACME_SHOP_PORT=7860
EXPOSE 7860

# Run uvicorn binding to all interfaces on the HF port
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "7860"]