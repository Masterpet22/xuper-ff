.class Lcom/xupertv/plus/tv/Cinema$6;
.super Ljava/lang/Object;
.source "Cinema.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/Cinema;->requestGuide()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/xupertv/plus/tv/Cinema;


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/Cinema;)V
    .locals 0

    .line 449
    iput-object p1, p0, Lcom/xupertv/plus/tv/Cinema$6;->this$0:Lcom/xupertv/plus/tv/Cinema;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic access$0(Lcom/xupertv/plus/tv/Cinema$6;)Lcom/xupertv/plus/tv/Cinema;
    .locals 0

    .line 449
    iget-object p0, p0, Lcom/xupertv/plus/tv/Cinema$6;->this$0:Lcom/xupertv/plus/tv/Cinema;

    return-object p0
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 450
    :try_start_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$6;->this$0:Lcom/xupertv/plus/tv/Cinema;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->getContext()Landroid/content/Context;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/Context;->getCacheDir()Ljava/io/File;

    move-result-object v0

    invoke-static {v0}, Lcom/xupertv/plus/tv/Guide;->download(Ljava/io/File;)Lcom/xupertv/plus/tv/Guide;

    move-result-object v0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception v0

    const/4 v0, 0x0

    .line 451
    :goto_0
    nop

    .line 452
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$6;->this$0:Lcom/xupertv/plus/tv/Cinema;

    new-instance v2, Lcom/xupertv/plus/tv/Cinema$6$1;

    invoke-direct {v2, p0, v0}, Lcom/xupertv/plus/tv/Cinema$6$1;-><init>(Lcom/xupertv/plus/tv/Cinema$6;Lcom/xupertv/plus/tv/Guide;)V

    invoke-virtual {v1, v2}, Lcom/xupertv/plus/tv/Cinema;->post(Ljava/lang/Runnable;)Z

    .line 456
    return-void
.end method
