BEGIN{
  status = 200
  status_msg = "OK"

  S_START = 1
  S_DONE = 2

  state = S_START
}

function render(file){
  if(getline <file == -1){
    file = "./404.html"
  }
  close(file)
  while(getline r <file > 0){
    body = body r
  }
}

function slog(message){
  print message >>"server.log"
  fflush("server.log")
}

NR == 1 {
  method = $1
  path= $2
}

state == S_START {
  if(method == "GET" && path == "/") {
    render("index.html")
  }
  else if(method == "GET"){
    file_path = "." path ".html"
    gsub(/\/\.\./, "/", file_path)
    render(file_path)
  }
  state = S_DONE
}

state == S_DONE {
  size = length(body)
  if(size == 0){
    satus = 404
    status_msg = "NOT FOUND"
    body = path " Not found"
  }
  ORS=""
  printf("HTTP/1.1 %d %s\r\n", status, status_msg)
  printf("Content-Length: %d\r\n", length(body))
  printf("Content-Type: text/html; charset=utf-8\r\n")
  printf("Connection: close\r\n")
  printf("\r\n")
  printf("%s", body)
  fflush()
  exit
}
