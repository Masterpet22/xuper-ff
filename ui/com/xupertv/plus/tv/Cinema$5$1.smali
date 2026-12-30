.class Lcom/xupertv/plus/tv/Cinema$5$1;
.super Ljava/lang/Object;
.source "Cinema.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/Cinema$5;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lcom/xupertv/plus/tv/Cinema$5;

.field private final synthetic val$url:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/Cinema$5;Ljava/lang/String;)V
    .locals 0

    .line 331
    iput-object p1, p0, Lcom/xupertv/plus/tv/Cinema$5$1;->this$1:Lcom/xupertv/plus/tv/Cinema$5;

    iput-object p2, p0, Lcom/xupertv/plus/tv/Cinema$5$1;->val$url:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 6

    .line 331
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$5$1;->this$1:Lcom/xupertv/plus/tv/Cinema$5;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$5;->access$0(Lcom/xupertv/plus/tv/Cinema$5;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-object v0, v0, Lcom/xupertv/plus/tv/Cinema;->running:Ljava/util/Set;

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$5$1;->val$url:Ljava/lang/String;

    invoke-interface {v0, v1}, Ljava/util/Set;->remove(Ljava/lang/Object;)Z

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$5$1;->this$1:Lcom/xupertv/plus/tv/Cinema$5;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$5;->access$0(Lcom/xupertv/plus/tv/Cinema$5;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-object v0, v0, Lcom/xupertv/plus/tv/Cinema;->cache:Landroid/util/LruCache;

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$5$1;->val$url:Ljava/lang/String;

    invoke-virtual {v0, v1}, Landroid/util/LruCache;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    if-nez v0, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$5$1;->this$1:Lcom/xupertv/plus/tv/Cinema$5;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$5;->access$0(Lcom/xupertv/plus/tv/Cinema$5;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-object v0, v0, Lcom/xupertv/plus/tv/Cinema;->failed:Ljava/util/Map;

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$5$1;->val$url:Ljava/lang/String;

    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J

    move-result-wide v2

    const-wide/32 v4, 0x15f90

    add-long/2addr v2, v4

    invoke-static {v2, v3}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v2

    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    :cond_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$5$1;->this$1:Lcom/xupertv/plus/tv/Cinema$5;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$5;->access$0(Lcom/xupertv/plus/tv/Cinema$5;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-boolean v0, v0, Lcom/xupertv/plus/tv/Cinema;->paused:Z

    if-nez v0, :cond_1

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$5$1;->this$1:Lcom/xupertv/plus/tv/Cinema$5;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$5;->access$0(Lcom/xupertv/plus/tv/Cinema$5;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->postInvalidateOnAnimation()V

    :cond_1
    return-void
.end method
