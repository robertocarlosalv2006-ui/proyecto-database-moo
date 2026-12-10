from urllib.parse import urlencode

from django.db import DatabaseError, connections
from django.shortcuts import redirect, render

# Cada rol usa una conexión distinta, definida en settings.py
ROLES = {"admin": "default", "vendedor": "vendedor"}


def consultar(alias, sql, datos=None):
    with connections[alias].cursor() as cursor:
        cursor.execute(sql, datos)
        columnas = [c[0] for c in cursor.description]
        return [dict(zip(columnas, f)) for f in cursor.fetchall()]


def ejecutar(alias, accion, f):
    consultas = {
        "agregar": (
            "INSERT INTO productos (nombre, precio, stock, categoria_id, fecha_ingreso) "
            "VALUES (%s, %s, %s, %s, CURDATE())",
            ("nombre", "precio", "stock", "categoria")),
        "stock": ("UPDATE productos SET stock = %s WHERE id = %s", ("stock", "id")),
        "precio": ("UPDATE productos SET precio = %s WHERE id = %s", ("precio", "id")),
        "eliminar": ("DELETE FROM productos WHERE id = %s", ("id",)),
    }
    sql, campos = consultas[accion]
    with connections[alias].cursor() as cursor:
        cursor.execute(sql, [f.get(c) for c in campos])


def inicio(request):
    rol = request.GET.get("rol", "vendedor")
    if rol not in ROLES:
        rol = "vendedor"
    alias = ROLES[rol]

    if request.method == "POST":
        try:
            ejecutar(alias, request.POST["accion"], request.POST)
            estado, msg = "ok", "Cambio guardado."
        except DatabaseError as e:
            codigo = e.args[0]
            estado = "error"
            if codigo in (1142, 1143):
                msg = f"MySQL denegó la acción: el rol {rol} no tiene permiso."
            elif codigo == 1451:
                msg = "No se puede eliminar: el producto tiene pedidos."
            else:
                msg = f"Error de la base de datos: {e}"
        return redirect("?" + urlencode({"rol": rol, "estado": estado, "msg": msg}))

    productos = consultar(alias, """
        SELECT p.id, p.nombre, p.precio, p.stock, c.nombre AS categoria
        FROM productos p LEFT JOIN categorias c ON p.categoria_id = c.id
        ORDER BY p.id""")
    return render(request, "productos.html", {
        "rol": rol,
        "estado": request.GET.get("estado"),
        "msg": request.GET.get("msg"),
        "productos": productos,
        "categorias": consultar(alias, "SELECT id, nombre FROM categorias"),
        "pedidos": consultar(alias, """
            SELECT c.nombre AS cliente, p.nombre AS producto, pe.cantidad
            FROM pedidos pe
            JOIN clientes c ON pe.cliente_id = c.id
            JOIN productos p ON pe.producto_id = p.id"""),
        "permisos": consultar(alias, "SHOW GRANTS"),
        "total_stock": sum(p["stock"] for p in productos),
    })


def comprar(request):
    if request.method == "POST":
        f = request.POST
        try:
            with connections["cliente"].cursor() as cursor:
                cursor.execute("CALL hacer_pedido(%s, %s, %s, %s)",
                               [f["nombre"], f["correo"], f["producto"], f["cantidad"]])
            estado, msg = "ok", "¡Pedido realizado!"
        except DatabaseError as e:
            estado = "error"
            msg = e.args[1] if e.args[0] == 1644 else f"No se pudo hacer el pedido: {e}"
        return redirect("?" + urlencode({"estado": estado, "msg": msg}))

    return render(request, "cliente.html", {
        "estado": request.GET.get("estado"),
        "msg": request.GET.get("msg"),
        "productos": consultar("cliente",
            "SELECT id, nombre, precio, stock FROM productos ORDER BY nombre"),
    })