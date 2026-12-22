import os

def file_exists(file_path):
    """Check if a file exists and 
    return True or False."""
    print(f"Python received path :{file_path}")
    file_path=os.path.abspath(file_path)
    return os.path.isfile(file_path)

