# import os
# import subprocess

# def show_file_in_explorer(file_path):
#     if os.path.exists(file_path):
#         abs_path= os.path.abspath(file_path)
#         subprocess.run(["explorer","file_path"])
#     else:
#         raise FileNotFoundError(f"The file {file_path} does not exist.");
from pywinauto  import Application


def check_file_in_explorer(file_name):
    app=Application(backend="uia").connect(title_re=".*File Explorer.*", active_only=True)
    window=app.top_window()
    window.print_control_identifiers(depth=2)
    # for child in window.descendants():
    #     print(f"Control Type: {child.control_type()},Name: {child.window_text()}")

    try:
        file_list=  window.child_window(control_type="List")
    except:
        file_list=window.child_window(control_type="Pane")
    if not file_list.exists():
        raise Exception("File list not found in File Explorer!")
    
    file_list=window.child_window(control_type="List")

    items=[item.window_text() for item in file_list.children()]
    return file_name in items