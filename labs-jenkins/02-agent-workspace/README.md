## Lab 02 — Chạy cùng pipeline trên một agent riêng

- Tạo thêm `một Container chạy Jenkins Agent` trên cùng homelab
- Đăng kí Node đó với label `homelab-agent`
- Chạy lại bài kiểm tra `whoami`, `hostname`, `pwd` Trên Node mới


- Quan sát: 
    - Nơi bấm `build Now` -> cùng Dashboard
    - Nơi thực thi lệnh:  -> Node do container agent cung cấp
    - hostname -> Hostname của container Agent
    - `pwd` -> workspace trên node agent
    - Công cụ dùng được -> công cụ có sẵn trong môi trường agent

###  Thực hiện

- [ ] Đăng ký một Node trên Jenkins Controller.
- [ ] Khởi chạy Jenkins Agent bằng Docker Compose.
- [ ] Thiết lập kết nối giữa Agent và Controller.
- [ ] Chỉ định Agent thông qua label trong Jenkinsfile.
- [ ] Kiểm tra sự khác biệt giữa workspace của Controller và Agent.
- [ ] Kiểm tra workspace có được giữ lại giữa các lần build không.



## B1

- Chạy Jenkins có các cấu hình cơ bản

```sh
docker compose up -d jenkins
```
- Đăng Ký node và lấy secret 

## B2: 

- Tạo ra container sử dụng image tải sẵn file jar
- truyền vào các env tương ứng liên quan đến workDir
- secret


## B4: 

- Chạy container

```sh
docker compose up -d jenkins-agent
```

## B5: Tạo Jenkinsfile để kiểm tra Agent

- Tạo file Jenkinsfile
- Tạo job tương ứng
- Việc chọn Agent sẽ trong nội dung của file `Jenkinsfile`


## kết quả 

```
Started by user duong
[Pipeline] Start of Pipeline
[Pipeline] node
Running on homelab-agent-docker in /home/jenkins/agent/workspace/Job agent workspace Jenkins
[Pipeline] {
[Pipeline] stage
[Pipeline] { (Inspect Agent)
[Pipeline] sh
+ echo === Current User ===
=== Current User ===
+ whoami
jenkins
+ echo === Hostname ===
=== Hostname ===
+ hostname
homelab-agent
+ echo === Working Directory ===
=== Working Directory ===
+ pwd
/home/jenkins/agent/workspace/Job agent workspace Jenkins
+ echo === Node Name ===
=== Node Name ===
+ echo homelab-agent-docker
homelab-agent-docker
+ echo === Workspace ===
=== Workspace ===
+ echo /home/jenkins/agent/workspace/Job agent workspace Jenkins
/home/jenkins/agent/workspace/Job agent workspace Jenkins
[Pipeline] }
[Pipeline] // stage
[Pipeline] }
[Pipeline] // node
[Pipeline] End of Pipeline
Finished: SUCCESS

```

## Thử nghiệm WOrkspace

```sh
stage('Test Workspace') {
    steps {
        sh '''
            echo "Build number: $BUILD_NUMBER" >> history.txt
            cat history.txt
            ls -la
        '''
    }
}
```

- Kiểm tra workspace còn tồn tại mỗi lần build hay không
```
Build number: 3
Build number: 4
Build number: 5
```

- 