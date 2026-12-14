# 07. Niveles básico e intermedio

El modelo se adopta por niveles para que la organización pueda empezar por lo urgente y crecer según su presupuesto y riesgo.

| Dimensión | Nivel básico | Nivel intermedio |
|---|---|---|
| Para quién | Organizaciones muy pequeñas o con poco presupuesto | Organizaciones de 10 a 30 equipos que manejan más datos personales |
| Qué incluye | pfSense con reglas básicas, servidores endurecidos, Lynis, ClamAV, respaldos cifrados y checklist mínimo | Todo lo básico, más Suricata, Zabbix, Fail2ban, Wazuh opcional, segmentación, VPN y pruebas periódicas |
| Fases de la guía | 1, 2, 3 y 5 (respaldos) | Todas |
| Resultado esperado | Menor superficie de ataque y respaldos restaurables | Detección, monitoreo, respuesta y mejora continua |
| Costo de licencias | $0 | $0 |
| Costo de implementación | Completar con precios de mercado | Completar con precios de mercado |

## Ruta de adopción sugerida

1. **Semana 1:** diagnóstico y levantamiento de inventario.
2. **Semana 2:** pfSense, segmentación y reglas básicas.
3. **Semana 3:** endurecimiento de servidores y respaldos.
4. **Semana 4:** ClamAV y revisión con Lynis.
5. **Semana 5:** Suricata, Zabbix y Fail2ban.
6. **Semana 6:** pruebas, ajustes y documentación.

## Costos

Completa la tabla con valores de tu mercado local. Incluye hardware reutilizado, horas de implementación, capacitación y mantención. No incluyas licencias de software libre.

| Concepto | Básico | Intermedio |
|---|---|---|
| Horas de implementación | | |
| Hardware adicional | | |
| Capacitación | | |
| Mantención mensual | | |
| Total estimado | | |

## Recomendaciones

- No implementes el nivel intermedio si el básico no está estable.
- Prueba siempre en un laboratorio antes de aplicar cambios en producción.
- Documenta cada cambio y mide antes y después.
- Revisa los respaldos al menos una vez al mes.
