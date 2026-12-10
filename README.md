# AGROMARKET (Django + MySQL)

Este proyecto utiliza **Django** conectado a una base de datos local en **MySQL**. El respaldo de la estructura y datos iniciales se encuentra dentro de la carpeta `database/`.

---

## Requisitos previos

Antes de ejecutar el proyecto, asegúrate de tener instalado en tu computadora:
* **Python 3.10 o superior**
* **MySQL Server** (o un entorno como XAMPP, Laragon o WampServer) encendido y funcionando.

---

## Pasos para instalar y correr el proyecto

### 1. Clonar el repositorio y crear el entorno virtual
Abre una terminal en la carpeta raíz del proyecto y ejecuta:

```bash
# Crear entorno virtual
python -m venv venv

# Activar entorno virtual (Windows)
venv\Scripts\activate

# Activar entorno virtual (Linux/Mac)
source venv/bin/activate
```

### 2. Instalar dependencias
Con el entorno virtual activado, instala Django y el conector de MySQL:

```bash
pip install django mysqlclient
```
*(Si `mysqlclient` da error en Windows, instala `pip install pymysql` en su lugar).*

### 3. Importar la base de datos desde la carpeta `database`
1. Abre tu gestor de MySQL (MySQL Workbench, phpMyAdmin o consola).
2. Crea una base de datos vacía con el nombre configurado en `basedatomusql/settings.py` (por ejemplo, **`proyecto_mysql`**).
3. Importa y ejecuta el archivo `.sql` ubicado dentro de la carpeta **`database/`** sobre esa base de datos recién creada.

### 4. Configurar credenciales en `basedatomusql/settings.py`
Abre el archivo `basedatomusql/settings.py` y ajusta los datos de conexión en la sección `DATABASES` según la configuración de tu MySQL local (usuario, contraseña y puerto):

```python
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.mysql',
        'NAME': 'proyecto_mysql',
        'USER': 'root',
        'PASSWORD': 'tu_contraseña_local',
        'HOST': '127.0.0.1',
        'PORT': '3306',
    }
}
```
> **Nota importante para colaborar:** No subas tu contraseña local al repositorio (`git push`). Si modificas `basedatomusql/settings.py` solo para poner tu clave local, evita incluir ese archivo en tus commits.

### 5. Aplicar migraciones y ejecutar el servidor
En la terminal (con el entorno virtual activo), corre los siguientes comandos:

```bash
python manage.py migrate
python manage.py runserver
```

Luego abre tu navegador en `http://127.0.0`.

