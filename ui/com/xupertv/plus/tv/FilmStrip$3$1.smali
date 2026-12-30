.class Lcom/xupertv/plus/tv/FilmStrip$3$1;
.super Ljava/lang/Object;
.source "FilmStrip.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/FilmStrip$3;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lcom/xupertv/plus/tv/FilmStrip$3;

.field private final synthetic val$j:Lcom/arthenica/ffmpegkit/FFmpegSession;


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/FilmStrip$3;Lcom/arthenica/ffmpegkit/FFmpegSession;)V
    .locals 0

    .line 60
    iput-object p1, p0, Lcom/xupertv/plus/tv/FilmStrip$3$1;->this$1:Lcom/xupertv/plus/tv/FilmStrip$3;

    iput-object p2, p0, Lcom/xupertv/plus/tv/FilmStrip$3$1;->val$j:Lcom/arthenica/ffmpegkit/FFmpegSession;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 60
    :try_start_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip$3$1;->this$1:Lcom/xupertv/plus/tv/FilmStrip$3;

    invoke-static {v0}, Lcom/xupertv/plus/tv/FilmStrip$3;->access$0(Lcom/xupertv/plus/tv/FilmStrip$3;)Lcom/xupertv/plus/tv/FilmStrip;

    move-result-object v0

    iget-object v0, v0, Lcom/xupertv/plus/tv/FilmStrip;->job:Lcom/arthenica/ffmpegkit/FFmpegSession;

    iget-object v1, p0, Lcom/xupertv/plus/tv/FilmStrip$3$1;->val$j:Lcom/arthenica/ffmpegkit/FFmpegSession;

    if-ne v0, v1, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip$3$1;->val$j:Lcom/arthenica/ffmpegkit/FFmpegSession;

    invoke-virtual {v0}, Lcom/arthenica/ffmpegkit/FFmpegSession;->getSessionId()J

    move-result-wide v0

    invoke-static {v0, v1}, Lcom/arthenica/ffmpegkit/FFmpegKit;->cancel(J)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    :catchall_0
    move-exception v0

    :cond_0
    :goto_0
    return-void
.end method
