.class Lcom/xupertv/plus/tv/FilmStrip$1$1;
.super Ljava/lang/Object;
.source "FilmStrip.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/FilmStrip$1;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lcom/xupertv/plus/tv/FilmStrip$1;

.field private final synthetic val$at:I

.field private final synthetic val$mark:I


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/FilmStrip$1;II)V
    .locals 0

    .line 18
    iput-object p1, p0, Lcom/xupertv/plus/tv/FilmStrip$1$1;->this$1:Lcom/xupertv/plus/tv/FilmStrip$1;

    iput p2, p0, Lcom/xupertv/plus/tv/FilmStrip$1$1;->val$mark:I

    iput p3, p0, Lcom/xupertv/plus/tv/FilmStrip$1$1;->val$at:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 18
    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip$1$1;->this$1:Lcom/xupertv/plus/tv/FilmStrip$1;

    invoke-static {v0}, Lcom/xupertv/plus/tv/FilmStrip$1;->access$0(Lcom/xupertv/plus/tv/FilmStrip$1;)Lcom/xupertv/plus/tv/FilmStrip;

    move-result-object v0

    iget v1, p0, Lcom/xupertv/plus/tv/FilmStrip$1$1;->val$mark:I

    iget v2, p0, Lcom/xupertv/plus/tv/FilmStrip$1$1;->val$at:I

    invoke-virtual {v0, v1, v2}, Lcom/xupertv/plus/tv/FilmStrip;->load(II)V

    return-void
.end method
