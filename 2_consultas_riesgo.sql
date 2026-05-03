Consultas aplicadas:

Consulta 1: Segmentación de clientes y Tasa de Fuga (Usando CTEs)
Esta consulta agrupa a los clientes por nivel de saldo y calcula qué 
porcentaje de ellos abandona el banco.


WITH SegmentacionSaldo AS (
    SELECT 
        churn,
        CASE 
            WHEN balance = 0 THEN 'Sin Saldo'
            WHEN balance > 0 AND balance <= 100000 THEN 'Saldo Bajo-Medio'
            WHEN balance > 100000 THEN 'Saldo Alto'
        END AS categoria_saldo
    FROM cliente_churn
)
SELECT 
    categoria_saldo,
    COUNT(*) AS total_clientes,
    SUM(churn) AS clientes_fugados,
    ROUND((SUM(churn) * 100.0) / COUNT(*), 2) AS tasa_fuga_porcentaje
FROM SegmentacionSaldo
GROUP BY categoria_saldo
ORDER BY tasa_fuga_porcentaje DESC;


Consulta 2: Ranking de riesgo geográfico por edades
Esta consulta ayuda a saber en qué país y rango de edad deben enfocar 
sus campañas de retención urgentes.


SELECT   
    CASE 
        WHEN age < 30 THEN 'Jovenes (18-29)'
        WHEN age BETWEEN 30 AND 50 THEN 'Adultos (30-50)'
        ELSE 'Mayores (50+)'
    END AS rango_edad,
	  CASE 
        WHEN country_germany = 1 THEN 'Alemania'
        WHEN country_spain = 1 THEN 'España'
        ELSE 'Francia'
    END AS pais,
      COUNT(churn) AS total_fugas,
    RANK() OVER(PARTITION BY CASE 
        WHEN country_germany = 1 THEN 'Alemania'
        WHEN country_spain = 1 THEN 'España'
        ELSE 'Francia'
    END ORDER BY COUNT(churn) DESC) as ranking_riesgo
FROM cliente_churn
WHERE churn = 1
GROUP BY 
    CASE 
        WHEN age < 30 THEN 'Jovenes (18-29)'
        WHEN age BETWEEN 30 AND 50 THEN 'Adultos (30-50)'
        ELSE 'Mayores (50+)'
    END,
    CASE 
        WHEN country_germany = 1 THEN 'Alemania'
        WHEN country_spain = 1 THEN 'España'
        ELSE 'Francia'
    END
ORDER BY pais, ranking_riesgo;
