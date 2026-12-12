from fastapi import FastAPI
from stockfish import Stockfish

app = FastAPI()
engine = Stockfish(path="./stockfish", depth=14)

@app.get("/")
def cek_status():
    return {"pesan": "Server Stockfish siap!"}

@app.get("/bestmove")
def cari_langkah(fen: str):
    if not engine.is_fen_valid(fen):
        return {"error": "Format FEN salah"}
    engine.set_fen_position(fen)
    return {"best_move": engine.get_best_move()}
  
