```
Started by user Bui Duc Duong
Obtained labs-jenkins/01-hello-homelab/Jenkinsfile from git https://github.com/buiduong2/VTI-DepOps.git
[Pipeline] Start of Pipeline
[Pipeline] node
Running on Jenkins in /var/jenkins_home/workspace/hello-homelab
[Pipeline] {
[Pipeline] stage
[Pipeline] { (Declarative: Checkout SCM)
[Pipeline] checkout
Selected Git installation does not exist. Using Default
The recommended git tool is: NONE
No credentials specified
Cloning the remote Git repository
Cloning repository https://github.com/buiduong2/VTI-DepOps.git
 > git init /var/jenkins_home/workspace/hello-homelab # timeout=10
Fetching upstream changes from https://github.com/buiduong2/VTI-DepOps.git
 > git --version # timeout=10
 > git --version # 'git version 2.47.3'
 > git fetch --tags --force --progress -- https://github.com/buiduong2/VTI-DepOps.git +refs/heads/*:refs/remotes/origin/* # timeout=10
 > git config remote.origin.url https://github.com/buiduong2/VTI-DepOps.git # timeout=10
 > git config --add remote.origin.fetch +refs/heads/*:refs/remotes/origin/* # timeout=10
Avoid second fetch
 > git rev-parse refs/remotes/origin/master^{commit} # timeout=10
Checking out Revision 330c2e5e1216c09d6116bde383e60b8f13d2152b (refs/remotes/origin/master)
 > git config core.sparsecheckout # timeout=10
 > git checkout -f 330c2e5e1216c09d6116bde383e60b8f13d2152b # timeout=10
Commit message: "jenkin hello-world"
First time build. Skipping changelog.
[Pipeline] }
[Pipeline] // stage
[Pipeline] withEnv
[Pipeline] {
[Pipeline] stage
[Pipeline] { (Inspect environment)
[Pipeline] sh
+ whoami
jenkins
+ hostname
9da049f40498
+ pwd
/var/jenkins_home/workspace/hello-homelab
[Pipeline] }
[Pipeline] // stage
[Pipeline] }
[Pipeline] // withEnv
[Pipeline] }
[Pipeline] // node
[Pipeline] End of Pipeline
Finished: SUCCESS

```


### kết qủa

- Jenkins đọc udnsg file định nghĩa pipeline

- `Declarative: Checkout SCM`: Pipeline tự checkout mã nguồn vào workspace. 
    - Lấy commit `330c2e5` từ `origin/master`



```sh
+ whoami
jenkins
+ hostname
9da049f40498
+ pwd
/var/jenkins_home/workspace/hello-homelab

```

- Jenkins chạy lệnh dưới tài khoản `Jenkins`
- Hostname -> 9da049f40498 . Hostname mà job thấy bên trong container Jenkins
- `pwd` -> /var/jenkins_home/workspace/hello-homelab 
    - Là thư mục làm việc của Job trong contaienr


- Finished: SUCCESS	Lần chạy đã hoàn thành thành công.