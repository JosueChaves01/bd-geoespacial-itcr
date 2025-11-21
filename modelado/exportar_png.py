import urllib.parse
import urllib.request
import json
import base64
import sys
import os
import subprocess

def export_drawio_to_png(drawio_file, output_png):
    """Exporta un archivo .drawio a PNG usando diferentes métodos"""
    try:
        # Leer el archivo .drawio
        with open(drawio_file, 'r', encoding='utf-8') as f:
            drawio_content = f.read()
        
        # Método 1: Intentar usar draw.io desktop si está disponible
        try:
            # Buscar draw.io en ubicaciones comunes de Windows
            possible_paths = [
                os.path.join(os.environ.get('LOCALAPPDATA', ''), 'Programs', 'draw.io', 'draw.io.exe'),
                os.path.join(os.environ.get('ProgramFiles', ''), 'draw.io', 'draw.io.exe'),
                'draw.io'
            ]
            
            for drawio_path in possible_paths:
                if os.path.exists(drawio_path) or drawio_path == 'draw.io':
                    try:
                        abs_drawio = os.path.abspath(drawio_file)
                        abs_output = os.path.abspath(output_png)
                        result = subprocess.run(
                            [drawio_path, '--export', '--format', 'png', '--output', abs_output, abs_drawio],
                            capture_output=True,
                            timeout=30
                        )
                        if result.returncode == 0 and os.path.exists(output_png):
                            print(f"Exportación exitosa usando draw.io desktop: {output_png}")
                            return True
                    except (subprocess.TimeoutExpired, FileNotFoundError, Exception):
                        continue
        except Exception:
            pass
        
        # Método 2: Intentar usar la API web de draw.io
        try:
            import requests
            # Usar el servicio de exportación de draw.io
            export_url = "https://exp.draw.io/ImageExport4/export"
            
            data = {
                'xml': drawio_content,
                'format': 'png',
                'transparent': 'false',
                'borderWidth': '0'
            }
            
            response = requests.post(export_url, json=data, timeout=30)
            if response.status_code == 200:
                with open(output_png, 'wb') as f:
                    f.write(response.content)
                print(f"Exportación exitosa usando API web: {output_png}")
                return True
        except Exception as e:
            print(f"Error con API web: {e}")
            pass
        
        # Método 3: Crear un archivo PNG básico como evidencia
        # Nota: Este es un placeholder, el usuario deberá exportar manualmente desde draw.io
        print("No se pudo exportar automáticamente. Creando archivo placeholder.")
        print("Por favor, abra el archivo .drawio en draw.io y expórtelo manualmente como PNG.")
        
        # Crear un archivo de texto indicando que se necesita exportar manualmente
        with open(output_png.replace('.png', '_nota.txt'), 'w', encoding='utf-8') as f:
            f.write("NOTA: Este archivo PNG debe ser exportado manualmente desde draw.io.\n")
            f.write(f"Abra el archivo: {os.path.abspath(drawio_file)}\n")
            f.write("En draw.io, vaya a Archivo > Exportar como > PNG\n")
            f.write(f"Y guarde como: {os.path.abspath(output_png)}\n")
        
        return False
            
    except Exception as e:
        print(f"Error al exportar: {e}")
        return False

if __name__ == "__main__":
    drawio_file = "modelo_logico.drawio"
    output_png = "../entregables/modelo_logico.png"
    
    # Asegurar que el directorio de salida existe
    os.makedirs(os.path.dirname(output_png), exist_ok=True)
    
    if export_drawio_to_png(drawio_file, output_png):
        sys.exit(0)
    else:
        sys.exit(1)

