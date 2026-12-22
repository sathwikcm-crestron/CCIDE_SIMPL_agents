import pyautogui
pyautogui.FAILSAFE=False
import time

def select_file(file_path):
    """
    Function too enter a file path in the windows file 
    dialog and press Enter.
    :param file_path: The full path of the file to be selected.
    """

    time.sleep(2)

    pyautogui.write(file_path)
    pyautogui.press("enter")

