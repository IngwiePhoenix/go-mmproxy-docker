import socket

with socket.create_connection(("haproxy", 2223)) as conn:
    print("Client address:", conn.getsockname())

    conn.sendall(b"Hello through PROXY protocol v2!\n")

    response = b""
    while True:
        data = conn.recv(4096)
        if not data:
            break
        response += data

    print(response.decode())
