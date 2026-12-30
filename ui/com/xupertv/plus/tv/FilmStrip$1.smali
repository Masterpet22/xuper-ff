.class Lcom/xupertv/plus/tv/FilmStrip$1;
.super Ljava/lang/Object;
.source "FilmStrip.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xupertv/plus/tv/FilmStrip;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/xupertv/plus/tv/FilmStrip;


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/FilmStrip;)V
    .locals 0

    .line 18
    iput-object p1, p0, Lcom/xupertv/plus/tv/FilmStrip$1;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic access$0(Lcom/xupertv/plus/tv/FilmStrip$1;)Lcom/xupertv/plus/tv/FilmStrip;
    .locals 0

    .line 18
    iget-object p0, p0, Lcom/xupertv/plus/tv/FilmStrip$1;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    return-object p0
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 18
    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip$1;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    iget v0, v0, Lcom/xupertv/plus/tv/FilmStrip;->seq:I

    iget-object v1, p0, Lcom/xupertv/plus/tv/FilmStrip$1;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    iget v1, v1, Lcom/xupertv/plus/tv/FilmStrip;->target:I

    sget-object v2, Lcom/xupertv/plus/tv/FilmStrip;->worker:Ljava/util/concurrent/ExecutorService;

    new-instance v3, Lcom/xupertv/plus/tv/FilmStrip$1$1;

    invoke-direct {v3, p0, v0, v1}, Lcom/xupertv/plus/tv/FilmStrip$1$1;-><init>(Lcom/xupertv/plus/tv/FilmStrip$1;II)V

    invoke-interface {v2, v3}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    return-void
.end method
