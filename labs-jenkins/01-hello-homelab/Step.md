## Xây dựng jobs

## B2: build Now

- Xem kết quả và báo cáo


## B3: Exec vào kiểm tra workspace

```sh
docker compose exec jenkins sh

duong@homelab:~/VTI-DepOps/labs-jenkins$ docker compose exec jenkins sh
$ cd /var/jenkins_home/workspace/hello-homelab
$ ls -la
total 44
drwxr-xr-x  9 jenkins jenkins 4096 Dec  6 03:24 .
drwxr-xr-x  4 jenkins jenkins 4096 Dec  6 03:24 ..
drwxr-xr-x  8 jenkins jenkins 4096 Dec  6 03:24 .git
-rw-r--r--  1 jenkins jenkins  399 Dec  6 03:24 .gitignore
-rw-r--r--  1 jenkins jenkins   12 Dec  6 03:24 README.md
drwxr-xr-x  2 jenkins jenkins 4096 Dec  6 03:24 assignment-terraform-02
drwxr-xr-x  3 jenkins jenkins 4096 Dec  6 03:24 day-02
drwxr-xr-x  3 jenkins jenkins 4096 Dec  6 03:24 day-03
drwxr-xr-x  3 jenkins jenkins 4096 Dec  6 03:24 lab-docker
drwxr-xr-x  3 jenkins jenkins 4096 Dec  6 03:24 labs-jenkins
drwxr-xr-x 11 jenkins jenkins 4096 Dec  6 03:24 labs-kubernetes

$ git log -1 --oneline
330c2e5 (HEAD, origin/master) jenkin hello-world

exit
```

- Kết quả. workspace nằm trong chính container của Docker trong Jenkins container
- Workspace vẫn được lưu lại ko xóa đi sau khi kết thúc job


## B4: build Now lại lần nữa để quan sát

- Kết quả ko clone lại repo vì đã có sẵn `.git`
