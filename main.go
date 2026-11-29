// A small program with heavy, pure-Go dependencies, so that compiling it takes real time.
package main

import (
	"context"
	"fmt"
	"os"
	"runtime"

	"github.com/aws/aws-sdk-go-v2/aws"
	"github.com/aws/aws-sdk-go-v2/service/s3"
	"github.com/jackc/pgx/v5/pgxpool"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
	"k8s.io/client-go/kubernetes"
	"k8s.io/client-go/rest"
)

func main() {
	if len(os.Args) > 1 && os.Args[1] == "version" {
		fmt.Printf("demo %s %s %s/%s\n", buildID, runtime.Version(), runtime.GOOS, runtime.GOARCH)
		return
	}
	// Never reached by the benchmark. It only makes the linker keep the dependencies.
	ctx := context.Background()
	_ = s3.NewFromConfig(aws.Config{Region: "us-east-1"})
	_, err := pgxpool.New(ctx, os.Getenv("PG_URL"))
	fmt.Println(err)
	_, err = mongo.Connect(ctx, options.Client().ApplyURI(os.Getenv("MONGO_URL")))
	fmt.Println(err)
	_, err = kubernetes.NewForConfig(&rest.Config{Host: os.Getenv("K8S_HOST")})
	fmt.Println(err)
}
