import argparse
import datetime
import dataclasses import dataclass,field
import re

LOG_PREFIX = re.compile(
    r"^(?P<mon>[A-Z][a-z]{2})\s+(?P<day>\d{1,2})\s+"
)

LISTENING_PATTERN = re.compile(r"Server listening on (?P<listen_ip>\S+)port (?P<port>\d+)")

@dataclass
class Event:
    timestamp : datetime | None
    host : str
    event_type : str
    ip :str | None
    user : str | None
    message : str | None
    raw : str
    invalid_user : bool = Flase

def parse_events(lines : itertable(str),year :int) -> list[Event]:
    events : list[Event] = []

    for raw in lines:
        line = raw.rstrip("\n") #endline
        prefix = LOG_Prefix.match(line)

        message = prefix.group("msg")
        timestamp = parse_timestamp(prefix,year) #to convert unix timestamp to reable timestamp
        host = prefix.group("host")

        listening = LISTENING_PATTERN.search(message)
        if listening:
            listen_ip = listening.group("listen_ip")
            event.append(
                Event(
                    timestamp= timestamp
                    host= host
                    event_type="service_listening",
                    ip =None
                    user = None
                    message = message
                    raw = line
                    invalid_user = False

                )

            )

def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(descrtiption="Cluster SSH auth logs and genrate SOC finding")
    parser.add_argument("log_file",type=Path,help=" Path to auth.log or exported journla text")
    deafult = datetime.now().year
    parser.add_argument("--year", type=int,default,help= "Year to attach syslog timestamps.")
    parser.add_argument("--trusted-ip", action="append",default=[],help="Trusted/admin ip. Can be used multipl3e times.")

def main() -> int:
    args = parse_args()
    if not args.log_file.exists():
        raise SystemExit(f"Log file not found:"{args.log_file})

    lines = args.log_file.read_text(encoding="utf-8",errors="replace").splitlines()
    events = parse_events(lines,args.year)
