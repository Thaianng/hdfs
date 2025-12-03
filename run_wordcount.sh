#!/bin/bash

echo "=========================================="
echo "HDFS Cluster Setup & WordCount MapReduce"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Step 1: Start the cluster
print_status "Bước 1: Khởi động cụm HDFS..."
docker-compose up -d

# Wait for NameNode to be ready
print_status "Đợi NameNode khởi động (60 giây)..."
sleep 60

# Check if namenode is healthy
print_status "Kiểm tra trạng thái NameNode..."
until docker exec namenode hdfs dfsadmin -report > /dev/null 2>&1; do
    print_warning "NameNode chưa sẵn sàng, đợi thêm 10 giây..."
    sleep 10
done

print_status "NameNode đã sẵn sàng!"

# Step 2: Check cluster status
print_status "Bước 2: Kiểm tra trạng thái cụm HDFS..."
docker exec namenode hdfs dfsadmin -report

# Step 3: Create input directory in HDFS
print_status "Bước 3: Tạo thư mục input trên HDFS..."
docker exec namenode hdfs dfs -mkdir -p /user/root/wordcount/input

# Step 4: Copy input file to HDFS
print_status "Bước 4: Copy file input.txt lên HDFS..."
docker exec namenode hdfs dfs -put /data/input.txt /user/root/wordcount/input/

# Verify the file is uploaded
print_status "Kiểm tra file đã upload:"
docker exec namenode hdfs dfs -ls /user/root/wordcount/input/

# Step 5: Run WordCount MapReduce job
print_status "Bước 5: Chạy WordCount MapReduce job..."
docker exec namenode hadoop jar /opt/hadoop-3.2.1/share/hadoop/mapreduce/hadoop-mapreduce-examples-3.2.1.jar wordcount /user/root/wordcount/input /user/root/wordcount/output

# Step 6: Check output
print_status "Bước 6: Hiển thị kết quả WordCount..."
echo ""
echo "=========================================="
echo "KẾT QUẢ WORDCOUNT:"
echo "=========================================="
docker exec namenode hdfs dfs -cat /user/root/wordcount/output/part-r-00000

echo ""
print_status "Hoàn thành! Truy cập Web UI:"
echo "  - NameNode UI: http://localhost:9870"
echo "  - ResourceManager UI: http://localhost:8088"
echo "  - HistoryServer UI: http://localhost:8188"
