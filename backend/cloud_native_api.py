from fastapi import FastAPI

app =  FastAPI()

@app.get("/")
def root():
    return {"message": "Hello World"} 

@app.get("/status")
def health():
    return {"status": "ok"}

@app.get("/stress")
def stress():
    for i in range (1*10**8):
        continue
    return {"message":"Stress test completed"}

