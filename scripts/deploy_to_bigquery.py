"""
Script para desplegar stored procedures convertidos a BigQuery
"""
from google.cloud import bigquery
from pathlib import Path
import os

class BigQueryDeployer:
    """Desplegador de stored procedures a BigQuery"""
    
    def __init__(self, project_id='deasol-prj-sandbox', dataset_id='sandbox'):
        self.project_id = project_id
        self.dataset_id = dataset_id
        self.client = None
        
    def connect(self):
        """Conectar a BigQuery"""
        try:
            self.client = bigquery.Client(project=self.project_id)
            print(f"✓ Conectado a BigQuery: {self.project_id}")
            return True
        except Exception as e:
            print(f"✗ Error conectando a BigQuery: {str(e)}")
            print("\nVerifica:")
            print("1. Que GOOGLE_APPLICATION_CREDENTIALS esté configurado")
            print("2. Que el archivo de credenciales sea válido")
            print("3. Que tengas permisos en el proyecto")
            return False
    
    def verify_dataset(self):
        """Verificar que el dataset existe"""
        try:
            dataset_ref = f"{self.project_id}.{self.dataset_id}"
            self.client.get_dataset(dataset_ref)
            print(f"✓ Dataset verificado: {dataset_ref}")
            return True
        except Exception as e:
            print(f"✗ Dataset no encontrado: {str(e)}")
            return False
    
    def deploy_procedure(self, sql_file):
        """Desplegar un stored procedure a BigQuery"""
        with open(sql_file, 'r', encoding='utf-8') as f:
            sql_content = f.read()
        
        # Remover comentarios al inicio (opcionales)
        lines = sql_content.split('\n')
        sql_lines = [line for line in lines if not line.strip().startswith('--')]
        sql_to_execute = '\n'.join(sql_lines)
        
        try:
            print(f"  Desplegando: {sql_file.name}...")
            query_job = self.client.query(sql_to_execute)
            query_job.result()  # Esperar a que complete
            print(f"  ✓ Desplegado exitosamente")
            return True
        except Exception as e:
            print(f"  ✗ Error desplegando: {str(e)}")
            return False
    
    def deploy_all(self, source_dir='bigquery', dry_run=False):
        """Desplegar todos los stored procedures convertidos"""
        source_path = Path(source_dir)
        
        if not source_path.exists():
            print(f"✗ Directorio no encontrado: {source_path}")
            return False
        
        if not dry_run:
            if not self.connect():
                return False
            
            if not self.verify_dataset():
                return False
        
        # Encontrar todos los archivos SQL convertidos
        sql_files = list(source_path.rglob('*_bq.sql'))
        
        if not sql_files:
            print(f"✗ No se encontraron archivos SQL en: {source_path}")
            return False
        
        print(f"\nEncontrados {len(sql_files)} stored procedures para desplegar\n")
        
        success_count = 0
        failed_count = 0
        
        for sql_file in sql_files:
            print(f"\n{sql_file.parent.name}/{sql_file.name}")
            
            if dry_run:
                print("  [DRY RUN] - No se desplegará")
                success_count += 1
            else:
                if self.deploy_procedure(sql_file):
                    success_count += 1
                else:
                    failed_count += 1
        
        print("\n" + "=" * 70)
        print(f"Resumen del despliegue:")
        print(f"  ✓ Exitosos: {success_count}")
        print(f"  ✗ Fallidos: {failed_count}")
        print("=" * 70)
        
        return failed_count == 0

if __name__ == "__main__":
    import sys
    
    dry_run = '--dry-run' in sys.argv
    
    if dry_run:
        print("=== MODO DRY RUN (no se desplegarán cambios) ===\n")
    
    deployer = BigQueryDeployer()
    deployer.deploy_all(dry_run=dry_run)



