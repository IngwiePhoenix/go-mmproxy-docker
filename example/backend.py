import socket

server = socket.socket()
server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
server.bind(("127.0.0.1", 9000))
server.listen()

print("Listening on 127.0.0.1:9000", flush=True)

while True:
    conn, peer = server.accept()

    with conn:
        print(f"Connection from {peer}", flush=True)

        data = conn.recv(4096)
        response = f"Backend sees {peer[0]}:{peer[1]}\n".encode()
        conn.sendall(response + data)
