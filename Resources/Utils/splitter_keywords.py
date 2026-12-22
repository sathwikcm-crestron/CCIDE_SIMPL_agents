import pyautogui
import time

def drag_splitter(start_x,start_y,move_x,move_y,duration=0.5):

    time.sleep(5)
    start_x=int(start_x)
    start_y=int(start_y)
    move_x=int(move_x)
    move_y=int(move_y)

    pyautogui.moveTo(start_x,start_y)
    pyautogui.mouseDown()
    pyautogui.moveRel(move_x,move_y,duration=duration)
    pyautogui.mouseUp()


# def printposition():

#     time.sleep(10)
#     position=pyautogui.position()
#     print(f"Mouse position is :${position}")


# printposition()