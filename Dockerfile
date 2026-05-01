FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    JUPYTER_TOKEN=pandas-etl-demo

WORKDIR /workspace

RUN apt-get update \
 && apt-get install -y --no-install-recommends build-essential \
 && rm -rf /var/lib/apt/lists/*

COPY requirements.txt /workspace/requirements.txt
RUN pip install --upgrade pip \
 && pip install -r /workspace/requirements.txt

COPY notebooks/ /workspace/notebooks/
COPY data/      /workspace/data/

RUN mkdir -p /workspace/output

EXPOSE 8888

CMD ["jupyter", "lab", \
     "--ip=0.0.0.0", \
     "--port=8888", \
     "--no-browser", \
     "--allow-root", \
     "--ServerApp.token=pandas-etl-demo", \
     "--ServerApp.password=", \
     "--ServerApp.root_dir=/workspace"]
