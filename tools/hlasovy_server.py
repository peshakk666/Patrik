"""Optional local /tts provider. No credentials. No downloads or paid API calls."""
import argparse, io, json, wave
from pathlib import Path
from http.server import BaseHTTPRequestHandler, HTTPServer
from functools import lru_cache

@lru_cache(maxsize=2)
def load_model(path):
    from piper import PiperVoice
    return PiperVoice.load(path)

def piper(row,models):
    from piper import SynthesisConfig
    voice=load_model(models[row["model"]])
    conf=SynthesisConfig(length_scale=1/max(.65,min(float(row["speed"]),1.4)))
    buf=io.BytesIO()
    with wave.open(buf,'wb') as wav:voice.synthesize_wav(row['text'],wav,syn_config=conf)
    return buf.getvalue()

def fixture(row,models):
    # Test the local transport without downloading a voice or generating speech.
    return (Path(__file__).resolve().parents[1]/'game/wild/string2.wav').read_bytes()

class Endpoint(BaseHTTPRequestHandler):
    def do_POST(self):
        if self.path!='/tts' or self.headers.get("Origin") or self.headers.get_content_type()!="application/json":
            self.send_error(403);return
        try:
            n=int(self.headers["Content-Length"])
            if not 0<n<=32768:raise ValueError("Body too large")
            data=json.loads(self.rfile.read(n))
            if not isinstance(data["text"],str) or not 1<=len(data["text"])<=4000:raise ValueError("Invalid text")
            buf=self.server.provider(data,self.server.models)
        except Exception as exc:
            self.log_error("%s",exc);self.send_error(400);return
        self.send_response(200)
        self.send_header("Content-Type","audio/wav")
        self.send_header("Content-Length",str(len(buf)))
        self.end_headers();self.wfile.write(buf)

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--models",help='JSON mapping model names to local .onnx paths')
    parser.add_argument("--test-tone",action="store_true",help='TEST ONLY. Return a chime, never speech.')
    args=parser.parse_args()
    if not args.models and not args.test_tone:parser.error("--models or --test-tone required")
    with HTTPServer(('127.0.0.1',18761),Endpoint) as host:
        host.models={} if args.test_tone else json.loads(Path(args.models).read_text(encoding="utf-8-sig"))
        host.provider=fixture if args.test_tone else piper
        print("TEST TONE" if args.test_tone else "Piper","127.0.0.1:18761",flush=True)
        host.serve_forever()
