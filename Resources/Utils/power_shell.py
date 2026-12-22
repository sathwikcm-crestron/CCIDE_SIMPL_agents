import subprocess

def execute_powershell_script(script_path,filespath,filecpath):
    """
    Executes a PowerShell script that prompts for input using Read-Host.
    :param script_path: Path to the Powershell script
    :param filespath: Simpl lpz path
    :param filecpath: Legacy lpz path
    """

    input_data=f"{filespath}\n{filecpath}\n"

    process=subprocess.run(
        ["powershell.exe","-ExecutionPolicy","Bypass","-File",script_path],
        input=input_data,
        text=True,
        capture_output=True
        )
    return process.stdout, process.stderr