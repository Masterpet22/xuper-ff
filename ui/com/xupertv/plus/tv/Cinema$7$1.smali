.class Lcom/xupertv/plus/tv/Cinema$7$1;
.super Ljava/lang/Object;
.source "Cinema.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/Cinema$7;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lcom/xupertv/plus/tv/Cinema$7;

.field private final synthetic val$batch:Ljava/util/ArrayList;

.field private final synthetic val$id:I


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/Cinema$7;ILjava/util/ArrayList;)V
    .locals 0

    .line 468
    iput-object p1, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    iput p2, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->val$id:I

    iput-object p3, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->val$batch:Ljava/util/ArrayList;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 469
    iget v0, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->val$id:I

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v1}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v1

    iget v1, v1, Lcom/xupertv/plus/tv/Cinema;->ticket:I

    if-eq v0, v1, :cond_0

    return-void

    :cond_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    const/4 v1, 0x0

    iput-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->waiting:Z

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget v2, v0, Lcom/xupertv/plus/tv/Cinema;->guideOffset:I

    iget-object v3, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->val$batch:Ljava/util/ArrayList;

    invoke-virtual {v3}, Ljava/util/ArrayList;->size()I

    move-result v3

    add-int/2addr v2, v3

    iput v2, v0, Lcom/xupertv/plus/tv/Cinema;->guideOffset:I

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->val$batch:Ljava/util/ArrayList;

    invoke-virtual {v2}, Ljava/util/ArrayList;->size()I

    move-result v2

    const/16 v3, 0x80

    if-ne v2, v3, :cond_1

    const/4 v1, 0x1

    :cond_1
    iput-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->hasGuide:Z

    .line 470
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-boolean v0, v0, Lcom/xupertv/plus/tv/Cinema;->quick:Z

    if-eqz v0, :cond_7

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-object v0, v0, Lcom/xupertv/plus/tv/Cinema;->page:Ljava/lang/String;

    const-string v1, "rd"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_2

    goto/16 :goto_2

    .line 471
    :cond_2
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->val$batch:Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_3
    :goto_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-nez v1, :cond_6

    .line 472
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-object v0, v0, Lcom/xupertv/plus/tv/Cinema;->rows:Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_4

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-object v0, v0, Lcom/xupertv/plus/tv/Cinema;->indexed:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_4

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v1}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v1

    iget-object v1, v1, Lcom/xupertv/plus/tv/Cinema;->indexed:Ljava/util/List;

    const-string v2, ""

    invoke-virtual {v0, v2, v1}, Lcom/xupertv/plus/tv/Cinema;->add(Ljava/lang/String;Ljava/util/List;)V

    .line 473
    :cond_4
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->count()I

    move-result v0

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v1}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v1

    iget v1, v1, Lcom/xupertv/plus/tv/Cinema;->x:I

    sub-int/2addr v0, v1

    const/16 v1, 0x14

    if-ge v0, v1, :cond_5

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-boolean v0, v0, Lcom/xupertv/plus/tv/Cinema;->hasGuide:Z

    if-eqz v0, :cond_5

    :try_start_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->nextGuide()V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_1

    :catch_0
    move-exception v0

    .line 474
    :cond_5
    :goto_1
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->invalidate()V

    .line 475
    return-void

    .line 471
    :cond_6
    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/xupertv/plus/tv/TvItem;

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v2}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v2

    iget-object v2, v2, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v2, v1}, Lcom/xupertv/plus/tv/NativeTvController;->blocked(Lcom/xupertv/plus/tv/TvItem;)Z

    move-result v2

    if-nez v2, :cond_3

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v2}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v2

    iget-object v2, v2, Lcom/xupertv/plus/tv/Cinema;->seen:Ljava/util/HashSet;

    invoke-virtual {v1}, Lcom/xupertv/plus/tv/TvItem;->getId()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_3

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema$7$1;->this$1:Lcom/xupertv/plus/tv/Cinema$7;

    invoke-static {v2}, Lcom/xupertv/plus/tv/Cinema$7;->access$0(Lcom/xupertv/plus/tv/Cinema$7;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v2

    iget-object v2, v2, Lcom/xupertv/plus/tv/Cinema;->indexed:Ljava/util/List;

    invoke-interface {v2, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto/16 :goto_0

    .line 470
    :cond_7
    :goto_2
    return-void
.end method
