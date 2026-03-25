from fastapi import FastAPI, HTTPException, UploadFile, File, Form
from fastapi.middleware.cors import CORSMiddleware
import pymysql
import bcrypt
import shutil
import os

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

def get_db():
    return pymysql.connect(
        host="localhost",
        port=3307,
        user="root",
        password="",
        database="paquexpress",
        cursorclass=pymysql.cursors.DictCursor
    )

# login
@app.post("/login")
def login(email: str = Form(...), password: str = Form(...)):
    db = get_db()
    cursor = db.cursor()
    cursor.execute("SELECT * FROM agentes WHERE email = %s", (email,))
    agente = cursor.fetchone()
    db.close()
    if not agente:
        raise HTTPException(status_code=401, detail="Credenciales inválidas")
    if not bcrypt.checkpw(password.encode(), agente["password_hash"].encode()):
        raise HTTPException(status_code=401, detail="Credenciales inválidas")
    return {"mensaje": "Login exitoso", "agente_id": agente["id"], "nombre": agente["nombre"]}

#m paquetes del agente
@app.get("/paquetes/{agente_id}")
def get_paquetes(agente_id: int):
    db = get_db()
    cursor = db.cursor()
    cursor.execute("SELECT * FROM paquetes WHERE agente_id = %s AND estado = 'pendiente'", (agente_id,))
    paquetes = cursor.fetchall()
    db.close()
    return paquetes

#Aqui registramos la entrega
@app.post("/entregas")
def registrar_entrega(
    paquete_id: int = Form(...),
    latitud: float = Form(...),
    longitud: float = Form(...),
    foto: UploadFile = File(...)
):
    # Guardar foto
    os.makedirs("fotos", exist_ok=True)
    foto_path = f"fotos/{paquete_id}_{foto.filename}"
    with open(foto_path, "wb") as f:
        shutil.copyfileobj(foto.file, f)

    db = get_db()
    cursor = db.cursor()
    cursor.execute(
        "INSERT INTO entregas (paquete_id, foto_path, latitud, longitud) VALUES (%s, %s, %s, %s)",
        (paquete_id, foto_path, latitud, longitud)
    )
    cursor.execute("UPDATE paquetes SET estado = 'entregado' WHERE id = %s", (paquete_id,))
    db.commit()
    db.close()
    return {"mensaje": "Entrega registrada correctamente"}

# actualizar contraseña con hash
@app.get("/setup")
def setup():
    db = get_db()
    cursor = db.cursor()
    hashed = bcrypt.hashpw("1234".encode(), bcrypt.gensalt()).decode()
    cursor.execute("UPDATE agentes SET password_hash = %s WHERE email = %s",
                   (hashed, "juan@paquexpress.com"))
    db.commit()
    db.close()
    return {"mensaje": "Password actualizado con hash"}