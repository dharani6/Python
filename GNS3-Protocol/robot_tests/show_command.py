from robot.api import logger
from robot.libraries.BuiltIn import BuiltIn


class ShowCommandLibrary:
    ROBOT_LIBRARY_SCOPE = "SUITE"

    def verify_show_version(self, router_name):
        """Run show version on a router and log the output."""
        connection = self._get_connection(router_name)
        output = connection.send_command("show version")

        if not output.strip():
            raise AssertionError(
                f"{router_name}: 'show version' returned no output"
            )

        logger.info(f"{router_name} show version:\n{output}")

    def _get_connection(self, router_name):
        """Reuse the connection created by the suite setup."""
        router_library = BuiltIn().get_library_instance("RouterConnections")
        return router_library.get_connection(router_name)