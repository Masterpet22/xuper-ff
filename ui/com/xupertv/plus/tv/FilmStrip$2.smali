.class Lcom/xupertv/plus/tv/FilmStrip$2;
.super Ljava/lang/Object;
.source "FilmStrip.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/FilmStrip;->abort()V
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

    .line 22
    iput-object p1, p0, Lcom/xupertv/plus/tv/FilmStrip$2;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    iput-object p2, p0, Lcom/xupertv/plus/tv/FilmStrip$2;->val$j:Lcom/arthenica/ffmpegkit/FFmpegSession;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 22
    :try_start_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip$2;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    iget-object v0, v0, Lcom/xupertv/plus/tv/FilmStrip;->job:Lcom/arthenica/ffmpegkit/FFmpegSession;

    iget-object v1, p0, Lcom/xupertv/plus/tv/FilmStrip$2;->val$j:Lcom/arthenica/ffmpegkit/FFmpegSession;

    if-ne v0, v1, :cond_0

    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip$2;->val$j:Lcom/arthenica/ffmpegkit/FFmpegSession;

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
