.class Lcom/xupertv/plus/tv/Cinema$4$1;
.super Ljava/lang/Object;
.source "Cinema.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/Cinema$4;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lcom/xupertv/plus/tv/Cinema$4;

.field private final synthetic val$value:Lcom/xupertv/plus/tv/Guide;


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/Cinema$4;Lcom/xupertv/plus/tv/Guide;)V
    .locals 0

    .line 302
    iput-object p1, p0, Lcom/xupertv/plus/tv/Cinema$4$1;->this$1:Lcom/xupertv/plus/tv/Cinema$4;

    iput-object p2, p0, Lcom/xupertv/plus/tv/Cinema$4$1;->val$value:Lcom/xupertv/plus/tv/Guide;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 5

    .line 303
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$4$1;->this$1:Lcom/xupertv/plus/tv/Cinema$4;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$4;->access$0(Lcom/xupertv/plus/tv/Cinema$4;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    const/4 v1, 0x0

    iput-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->fetching:Z

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$4$1;->this$1:Lcom/xupertv/plus/tv/Cinema$4;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$4;->access$0(Lcom/xupertv/plus/tv/Cinema$4;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v1

    iget-object v3, p0, Lcom/xupertv/plus/tv/Cinema$4$1;->val$value:Lcom/xupertv/plus/tv/Guide;

    if-eqz v3, :cond_1

    iget-object v3, p0, Lcom/xupertv/plus/tv/Cinema$4$1;->val$value:Lcom/xupertv/plus/tv/Guide;

    iget-object v3, v3, Lcom/xupertv/plus/tv/Guide;->slots:Ljava/util/Map;

    invoke-interface {v3}, Ljava/util/Map;->isEmpty()Z

    move-result v3

    if-eqz v3, :cond_0

    goto :goto_0

    :cond_0
    const-wide/32 v3, 0x1499700

    goto :goto_1

    :cond_1
    :goto_0
    const-wide/32 v3, 0x927c0

    :goto_1
    add-long/2addr v1, v3

    iput-wide v1, v0, Lcom/xupertv/plus/tv/Cinema;->guideTime:J

    .line 304
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$4$1;->val$value:Lcom/xupertv/plus/tv/Guide;

    if-eqz v0, :cond_2

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$4$1;->val$value:Lcom/xupertv/plus/tv/Guide;

    iget-object v0, v0, Lcom/xupertv/plus/tv/Guide;->slots:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_2

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$4$1;->this$1:Lcom/xupertv/plus/tv/Cinema$4;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$4;->access$0(Lcom/xupertv/plus/tv/Cinema$4;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$4$1;->val$value:Lcom/xupertv/plus/tv/Guide;

    iput-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->guide:Lcom/xupertv/plus/tv/Guide;

    :cond_2
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$4$1;->this$1:Lcom/xupertv/plus/tv/Cinema$4;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$4;->access$0(Lcom/xupertv/plus/tv/Cinema$4;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->invalidate()V

    .line 305
    return-void
.end method
