.class Lcom/xupertv/plus/tv/FilmStrip$3;
.super Ljava/lang/Object;
.source "FilmStrip.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/FilmStrip;->load(II)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/xupertv/plus/tv/FilmStrip;

.field private final synthetic val$j:Lcom/arthenica/ffmpegkit/FFmpegSession;


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/FilmStrip;Lcom/arthenica/ffmpegkit/FFmpegSession;)V
    .locals 0

    .line 60
    iput-object p1, p0, Lcom/xupertv/plus/tv/FilmStrip$3;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    iput-object p2, p0, Lcom/xupertv/plus/tv/FilmStrip$3;->val$j:Lcom/arthenica/ffmpegkit/FFmpegSession;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic access$0(Lcom/xupertv/plus/tv/FilmStrip$3;)Lcom/xupertv/plus/tv/FilmStrip;
    .locals 0

    .line 60
    iget-object p0, p0, Lcom/xupertv/plus/tv/FilmStrip$3;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    return-object p0
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 60
    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip$3;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    iget-object v0, v0, Lcom/xupertv/plus/tv/FilmStrip;->job:Lcom/arthenica/ffmpegkit/FFmpegSession;

    iget-object v1, p0, Lcom/xupertv/plus/tv/FilmStrip$3;->val$j:Lcom/arthenica/ffmpegkit/FFmpegSession;

    if-ne v0, v1, :cond_0

    sget-object v0, Lcom/xupertv/plus/tv/FilmStrip;->cancel:Ljava/util/concurrent/ExecutorService;

    new-instance v1, Lcom/xupertv/plus/tv/FilmStrip$3$1;

    iget-object v2, p0, Lcom/xupertv/plus/tv/FilmStrip$3;->val$j:Lcom/arthenica/ffmpegkit/FFmpegSession;

    invoke-direct {v1, p0, v2}, Lcom/xupertv/plus/tv/FilmStrip$3$1;-><init>(Lcom/xupertv/plus/tv/FilmStrip$3;Lcom/arthenica/ffmpegkit/FFmpegSession;)V

    invoke-interface {v0, v1}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    :cond_0
    return-void
.end method
