FROM python:3.11-slim
RUN apt-get update && apt-get install -y --no-install-recommends tesseract-ocr curl ca-certificates && rm -rf /var/lib/apt/lists/*
RUN mkdir -p /opt/tess && curl -sL -o /opt/tess/ara.traineddata https://github.com/tesseract-ocr/tessdata_best/raw/main/ara.traineddata \
 && curl -sL -o /opt/tess/eng.traineddata https://github.com/tesseract-ocr/tessdata_best/raw/main/eng.traineddata
WORKDIR /app
COPY apisuite.b64 .
RUN base64 -d apisuite.b64 > a.tgz && tar xzf a.tgz && rm a.tgz apisuite.b64
WORKDIR /app/apisuite
RUN pip install --no-cache-dir -r requirements.txt
ENV FATURAH_TESSDATA=/opt/tess METER_DB=/tmp/usage.db SERVICE=lisan
CMD uvicorn ${SERVICE}.app:app --host 0.0.0.0 --port ${PORT:-10000} --workers 1
