FROM python:3.10-slim
WORKDIR /app
RUN apt-get update && apt-get install -y wget tar && \
    wget -O stockfish.tar https://github.com && \
    tar -xf stockfish.tar && \
    mv stockfish/stockfish-ubuntu-x86-64 ./stockfish && \
    chmod +x ./stockfish && \
    rm -rf stockfish.tar stockfish/
COPY requirements.txt main.py ./
RUN pip install --no-cache-dir -r requirements.txt
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "10000"]
