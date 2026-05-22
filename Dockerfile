FROM sagemath/sagemath:latest

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
        git \
        python3-pip \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt .
RUN pip3 install --no-cache-dir -r requirements.txt && \
    pip3 install --no-cache-dir "scipy>=1.11"

# Clone lattice-estimator at build time
RUN git clone https://github.com/malb/lattice-estimator.git /opt/lattice-estimator

COPY app/ ./app/
COPY sage_worker/ ./sage_worker/

ENV SAGE_BIN=/usr/bin/sage \
    ESTIMATOR_PATH=/opt/lattice-estimator \
    ESTIMATOR_TIMEOUT=120 \
    ALLOWED_ORIGINS=http://localhost:5173

EXPOSE 8000

CMD ["python3", "-m", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
