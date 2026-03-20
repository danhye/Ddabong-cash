from contextlib import asynccontextmanager
import logging

from fastapi import FastAPI

from app.api.router import router


logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(name)s - %(message)s",
)


@asynccontextmanager
async def lifespan(_: FastAPI):
    yield


app = FastAPI(
    title="Review Analysis AI Service",
    version="0.1.0",
    lifespan=lifespan,
)
app.include_router(router)
