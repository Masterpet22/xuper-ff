.class Lcom/xupertv/plus/tv/FilmStrip$4;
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

.field private final synthetic val$at:I

.field private final synthetic val$mark:I

.field private final synthetic val$result:Landroid/graphics/Bitmap;

.field private final synthetic val$sec:I


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/FilmStrip;ILandroid/graphics/Bitmap;II)V
    .locals 0

    .line 67
    iput-object p1, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    iput p2, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->val$mark:I

    iput-object p3, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->val$result:Landroid/graphics/Bitmap;

    iput p4, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->val$sec:I

    iput p5, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->val$at:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 68
    iget v0, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->val$mark:I

    iget-object v1, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    iget v1, v1, Lcom/xupertv/plus/tv/FilmStrip;->seq:I

    if-ne v0, v1, :cond_4

    sget-object v0, Lcom/xupertv/plus/tv/FilmStrip;->active:Lcom/xupertv/plus/tv/FilmStrip;

    iget-object v1, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    if-eq v0, v1, :cond_0

    goto :goto_1

    .line 69
    :cond_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->val$result:Landroid/graphics/Bitmap;

    if-eqz v0, :cond_2

    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    iget-object v0, v0, Lcom/xupertv/plus/tv/FilmStrip;->cache:Ljava/util/LinkedHashMap;

    monitor-enter v0

    :try_start_0
    iget-object v1, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    iget-object v1, v1, Lcom/xupertv/plus/tv/FilmStrip;->cache:Ljava/util/LinkedHashMap;

    iget v2, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->val$sec:I

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    iget-object v3, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->val$result:Landroid/graphics/Bitmap;

    invoke-virtual {v1, v2, v3}, Ljava/util/LinkedHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    iget-object v1, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    iget-object v1, v1, Lcom/xupertv/plus/tv/FilmStrip;->cache:Ljava/util/LinkedHashMap;

    invoke-virtual {v1}, Ljava/util/LinkedHashMap;->size()I

    move-result v1

    const/16 v2, 0x12

    if-le v1, v2, :cond_1

    iget-object v1, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    iget-object v1, v1, Lcom/xupertv/plus/tv/FilmStrip;->cache:Ljava/util/LinkedHashMap;

    iget-object v2, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    iget-object v2, v2, Lcom/xupertv/plus/tv/FilmStrip;->cache:Ljava/util/LinkedHashMap;

    invoke-virtual {v2}, Ljava/util/LinkedHashMap;->keySet()Ljava/util/Set;

    move-result-object v2

    invoke-interface {v2}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v2

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/util/LinkedHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    :cond_1
    monitor-exit v0

    goto :goto_0

    :catchall_0
    move-exception v1

    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw v1

    .line 70
    :cond_2
    iget v0, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->val$sec:I

    iget v1, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->val$at:I

    if-ne v0, v1, :cond_3

    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    const/4 v1, 0x1

    iput v1, v0, Lcom/xupertv/plus/tv/FilmStrip;->fail:I

    .line 71
    :cond_3
    :goto_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/FilmStrip$4;->this$0:Lcom/xupertv/plus/tv/FilmStrip;

    iget-object v0, v0, Lcom/xupertv/plus/tv/FilmStrip;->view:Landroid/view/View;

    invoke-virtual {v0}, Landroid/view/View;->invalidate()V

    .line 72
    return-void

    .line 68
    :cond_4
    :goto_1
    return-void
.end method
