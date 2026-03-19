# Report API\nfrom fastapi import APIRouter\nrouter = APIRouter()\n@router.get('/')\nasync def get_report():\n    return {'status': 'ok'}\n
