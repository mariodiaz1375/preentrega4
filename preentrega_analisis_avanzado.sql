-- CTE: ventas_mensuales
WITH ventas_mensuales AS (
    SELECT 
        DATE_TRUNC('month', p.fecha_pedido) AS mes,
        c.nombre_categoria AS categoria,
        SUM(p.total) AS venta_total
    FROM 
        pedidos p
	-- join con todas las tablas necesarias para la consulta
    INNER JOIN
        detalle_pedidos dp ON p.pedido_id = dp.pedido_id 
    INNER JOIN 
        productos pr ON dp.producto_id = pr.producto_id
	INNER JOIN
		categorias c ON pr.categoria_id = c.categoria_id
    GROUP BY 
		-- se agrupa por el mes y nombre de categoria
        DATE_TRUNC('month', p.fecha_pedido),
        c.nombre_categoria
),
-- CTE 2: metricas_venta
metricas_ventana AS (
    SELECT 
		-- seleccionamos de la primer cte
        mes,
        categoria,
        venta_total,
        
        -- ranking de las categorias mas vendidas en cada mes
        DENSE_RANK() OVER (
            PARTITION BY mes 
            ORDER BY venta_total DESC
        ) AS ranking_mes,
        
        -- total acumulado de ventas por categoria a traves del tiempo
        SUM(venta_total) OVER (
            PARTITION BY categoria 
            ORDER BY mes
        ) AS venta_acumulada,

        -- promedio historico general de ventas para cada categoría (utilizado para la comparativa)
        AVG(venta_total) OVER (
            PARTITION BY categoria
        ) AS promedio_historico_categoria
    FROM 
        ventas_mensuales
)
-- SELECT principal usando ambas CTE's
SELECT 
    mes,
    categoria,
    venta_total,
    ranking_mes,
    venta_acumulada,
    ROUND(promedio_historico_categoria, 2) AS promedio_historico_cat, -- redondeo para mejor presentacion
    
    -- comparativa condicional: compara la venta del mes con el promedio historico de su categoría
    CASE 
        WHEN venta_total >= promedio_historico_categoria THEN 'Exitoso'
        ELSE 'Bajo el promedio'
    END AS comparativa_promedio
FROM 
    metricas_ventana
ORDER BY 
	mes,
	ranking_mes,
	categoria;


-- select * from categorias
-- select * from pedidos
-- select * from detalle_pedidos
-- select * from productos