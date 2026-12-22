from robot.api.deco import keyword, library
from robot.libraries.BuiltIn import BuiltIn
from selenium.webdriver.common.action_chains import ActionChains
from selenium.webdriver.common.keys import Keys


@library(scope="GLOBAL", auto_keywords=False)
class modifier_click:
    """Mouse actions performed while modifier keys (SHIFT/CONTROL/ALT or a plain character) are held."""

    @staticmethod
    def _keys(names):
        return [getattr(Keys, name.upper(), name) for name in names]

    @staticmethod
    def _selenium():
        return BuiltIn().get_library_instance("SeleniumLibrary")

    def _run(self, locator, keys, action):
        selenium = self._selenium()
        element = selenium.find_element(locator)
        chain = ActionChains(selenium.driver)
        for key in keys:
            chain.key_down(key)
        action(chain, element)
        for key in reversed(keys):
            chain.key_up(key)
        chain.perform()

    @keyword
    def double_click_element_with_keys_held(self, locator, *key_names):
        """Double-clicks ``locator`` while ``key_names`` (e.g. SHIFT, CONTROL, ALT, a) are held down."""
        self._run(locator, self._keys(key_names), lambda chain, el: chain.double_click(el))

    @keyword
    def click_element_with_keys_held(self, locator, *key_names):
        self._run(locator, self._keys(key_names), lambda chain, el: chain.click(el))

    @keyword
    def drag_element_with_keys_held(self, source_locator, target_locator, *key_names):
        target = self._selenium().find_element(target_locator)
        self._run(source_locator, self._keys(key_names),
                  lambda chain, el: chain.click_and_hold(el).move_to_element(target).release(target))
