from SeleniumLibrary import SeleniumLibrary

class CustomLogger:
    def  __init__(self):
        self.seleniumlib=SeleniumLibrary()

    def get_browser_logs(self):
        driver=self.seleniumlib.driver
        logs=driver.get_log("browser")
        return logs 