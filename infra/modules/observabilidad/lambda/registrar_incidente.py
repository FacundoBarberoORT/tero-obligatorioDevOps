import json
import os
from datetime import datetime, timezone


def handler(event, context):
    """Registra en formato JSON cada cambio de estado de una alarma de CloudWatch."""
    registrados = 0
    for record in event.get("Records", []):
        crudo = record["Sns"]["Message"]
        try:
            mensaje = json.loads(crudo)
        except ValueError:
            mensaje = {"NewStateReason": crudo}
        incidente = {
            "evento": "incidente",
            "ambiente": os.environ.get("AMBIENTE", "desconocido"),
            "alarma": mensaje.get("AlarmName"),
            "estado": mensaje.get("NewStateValue"),
            "estado_anterior": mensaje.get("OldStateValue"),
            "motivo": mensaje.get("NewStateReason"),
            "metrica": mensaje.get("Trigger", {}).get("MetricName"),
            "momento_alarma": mensaje.get("StateChangeTime"),
            "registrado_en": datetime.now(timezone.utc).isoformat(),
            "procedimiento": "docs/runbooks.md",
        }
        print(json.dumps(incidente, ensure_ascii=False))
        registrados += 1
    return {"registrados": registrados}
