# Healthcheck API\nfrom fastapi import APIRouter\nrouter = APIRouter()\n@router.get('/')\nasync def health():\n    return {'status': 'healthy'}\n
