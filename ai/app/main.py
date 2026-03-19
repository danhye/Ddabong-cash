# FastAPI entry point\nfrom fastapi import FastAPI\n\napp = FastAPI()\n\nfrom app.api.router import router\napp.include_router(router)\n
