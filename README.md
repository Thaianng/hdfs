# HDFS Cluster với 3 DataNode và MapReduce WordCount

## Mô tả

Dự án này thiết lập một cụm Hadoop HDFS với 3 DataNode sử dụng Docker Compose và chạy ứng dụng MapReduce WordCount.

## Kiến trúc

```
                    ┌─────────────────┐
                    │    NameNode     │
                    │   (Master)      │
                    │   Port: 9870    │
                    └────────┬────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
        ▼                    ▼                    ▼
┌───────────────┐   ┌───────────────┐   ┌───────────────┐
│   DataNode1   │   │   DataNode2   │   │   DataNode3   │
│   (Worker)    │   │   (Worker)    │   │   (Worker)    │
└───────────────┘   └───────────────┘   └───────────────┘

                    ┌─────────────────┐
                    │ResourceManager  │
                    │   (YARN)        │
                    │   Port: 8088    │
                    └────────┬────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
        ▼                    ▼                    ▼
┌───────────────┐   ┌───────────────┐   ┌───────────────┐
│ NodeManager1  │   │ NodeManager2  │   │ NodeManager3  │
│   (Worker)    │   │   (Worker)    │   │   (Worker)    │
└───────────────┘   └───────────────┘   └───────────────┘
```

## Thành phần

| Service | Mô tả | Port |
|---------|-------|------|
| NameNode | Quản lý metadata của HDFS | 9870 (Web UI), 9000 (HDFS) |
| DataNode 1-3 | Lưu trữ dữ liệu thực tế | - |
| ResourceManager | Quản lý tài nguyên YARN | 8088 (Web UI) |
| NodeManager 1-3 | Thực thi các container cho MapReduce | - |
| HistoryServer | Lưu lịch sử các job | 8188 (Web UI) |

## Hướng dẫn sử dụng

### 1. Khởi động cụm

```bash
cd hdfs-cluster
docker-compose up -d
```

### 2. Kiểm tra trạng thái cụm

```bash
# Kiểm tra các container đang chạy
docker-compose ps

# Kiểm tra HDFS cluster health
docker exec namenode hdfs dfsadmin -report
```

### 3. Chạy WordCount (Tự động)

```bash
chmod +x run_wordcount.sh
./run_wordcount.sh
```

### 4. Chạy WordCount (Thủ công)

```bash
# Tạo thư mục input trên HDFS
docker exec namenode hdfs dfs -mkdir -p /user/root/wordcount/input

# Copy file input lên HDFS
docker exec namenode hdfs dfs -put /data/input.txt /user/root/wordcount/input/

# Kiểm tra file đã upload
docker exec namenode hdfs dfs -ls /user/root/wordcount/input/

# Chạy WordCount MapReduce
docker exec namenode hadoop jar /opt/hadoop-3.2.1/share/hadoop/mapreduce/hadoop-mapreduce-examples-3.2.1.jar wordcount /user/root/wordcount/input /user/root/wordcount/output

# Xem kết quả
docker exec namenode hdfs dfs -cat /user/root/wordcount/output/part-r-00000
```

### 5. Dừng cụm

```bash
docker-compose down

# Xóa cả dữ liệu volumes
docker-compose down -v
```

## Web UI

- **NameNode UI**: http://localhost:9870
  - Xem trạng thái HDFS
  - Browse file system
  - Kiểm tra DataNode health

- **ResourceManager UI**: http://localhost:8088
  - Xem các job đang chạy/đã hoàn thành
  - Theo dõi tài nguyên cluster

- **HistoryServer UI**: http://localhost:8188
  - Xem lịch sử các MapReduce job

## Cấu trúc thư mục

```
hdfs-cluster/
├── docker-compose.yml    # Cấu hình Docker Compose
├── data/
│   └── input.txt         # File input cho WordCount
├── run_wordcount.sh      # Script tự động chạy WordCount
└── README.md             # Tài liệu hướng dẫn
```

## MapReduce WordCount Flow

```
Input Text File
      │
      ▼
┌─────────────┐
│    Map      │  → Tách văn bản thành các cặp (word, 1)
│   Phase     │
└─────────────┘
      │
      ▼
┌─────────────┐
│   Shuffle   │  → Nhóm các cặp theo key (word)
│   & Sort    │
└─────────────┘
      │
      ▼
┌─────────────┐
│   Reduce    │  → Tổng hợp count cho mỗi word
│   Phase     │
└─────────────┘
      │
      ▼
Output: (word, total_count)
```

## Lưu ý

1. Đảm bảo Docker và Docker Compose đã được cài đặt
2. Cần ít nhất 4GB RAM cho cluster
3. Các port 9870, 8088, 8188, 9000 cần được available
4. Lần đầu chạy sẽ download images (~2GB)

## Troubleshooting

### NameNode không khởi động
```bash
# Kiểm tra logs
docker logs namenode

# Format lại NameNode (xóa dữ liệu cũ)
docker-compose down -v
docker-compose up -d
```

### DataNode không kết nối được
```bash
# Kiểm tra network
docker network inspect hdfs-cluster_hadoop-network

# Kiểm tra logs của DataNode
docker logs datanode1
```

### Job MapReduce fail
```bash
# Kiểm tra logs của ResourceManager
docker logs resourcemanager

# Kiểm tra YARN applications
docker exec namenode yarn application -list -appStates ALL
```
